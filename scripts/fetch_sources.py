#!/usr/bin/env python3
"""Bundesrecht konsolidiert (RIS-Applikation BrKons) über die OGD-RIS API erfassen und prüfen.

Die Dokumentation der Schnittstelle ist das OGD-RIS API Handbuch (siehe
sources/manifest.json). Ein Abruf bindet sich an eine Gesetzesnummer und einen
Fassungsstichtag. Die Dokumentliste liefert für jede Dokumentationseinheit
(Paragraph, Artikel, Anlage) Metadaten und die Adresse des RIS-XML. Jede Datei
wird bytegenau gespeichert und über SHA-256 im Manifest nachgewiesen.
"""

import argparse
import hashlib
import json
import os
import re
import sys
import tempfile
import threading
import time
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "sources/manifest.json"
API = "https://data.bka.gv.at/ris/api/v2.6"
USER_AGENT = "lean4austrianlaw/0.1 (Archivierung des Bundesrechts konsolidiert für Quellenprüfungen)"
PAGE_SIZE = "OneHundred"
WORKERS = 4
NAMESPACE = "{http://www.bka.gv.at}"
RETRY_STATUS = (429, 500, 502, 503, 504)
_print_lock = threading.Lock()


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def log(message):
    with _print_lock:
        print(message, flush=True)


def fetch(url, attempts=5):
    """Eine RIS-Datei mit zurückhaltender Wiederholung abrufen."""
    for attempt in range(1, attempts + 1):
        request = Request(url, headers={"User-Agent": USER_AGENT, "Accept": "*/*"})
        try:
            with urlopen(request, timeout=90) as response:
                return response.read(), {
                    "status": response.status,
                    "date": response.headers.get("Date", ""),
                    "lastModified": response.headers.get("Last-Modified", ""),
                    "etag": response.headers.get("ETag", ""),
                    "contentType": response.headers.get("Content-Type", ""),
                }
        except HTTPError as error:
            if error.code not in RETRY_STATUS or attempt == attempts:
                raise
            delay = 2 ** attempt
        except (URLError, TimeoutError, ConnectionError):
            if attempt == attempts:
                raise
            delay = 2 ** attempt
        log(f"  Wiederholung in {delay}s: {url}")
        time.sleep(delay)
    raise RuntimeError(f"Abruf fehlgeschlagen: {url}")


def query_url(path, **parameters):
    return f"{API}/{path}?{urlencode(parameters)}"


def in_force_on(document, day):
    """Rechtliche Zeitgrenzen eines Dokuments (Inkrafttreten, Außerkrafttreten)."""
    if document["inKraftVon"] and document["inKraftVon"] > day:
        return False
    if document["inKraftBis"] and document["inKraftBis"] <= day:
        return False
    return True


def capture_list(gesetzesnummer, fassung_vom, target):
    """Die paginierte Dokumentliste abrufen: einer Fassung oder dem gesamten Fassungsverlauf."""
    parameters = {"Applikation": "BrKons", "Gesetzesnummer": gesetzesnummer,
                  "DokumenteProSeite": PAGE_SIZE}
    if fassung_vom:
        parameters["Fassung.FassungVom"] = fassung_vom
    documents = []
    pages = []
    page = 1
    while True:
        url = query_url("Bundesrecht", Seitennummer=page, **parameters)
        data, headers = fetch(url)
        path = target / f"list-{page:02d}.json"
        path.write_bytes(data)
        result = json.loads(data)["OgdSearchResult"]["OgdDocumentResults"]
        hits = int(result["Hits"]["#text"])
        references = result["OgdDocumentReference"]
        pages.append({"path": relative(path), "url": url, "sha256": sha256(data),
                      "bytes": len(data), "retrievedAt": now(), "httpDate": headers["date"],
                      "documents": len(references), "hits": hits})
        documents.extend(document_metadata(reference) for reference in references)
        log(f"  Seite {page}: {len(references)} Dokumente (von {hits})")
        if len(documents) >= hits or not references:
            break
        page += 1
    if len(documents) != hits:
        raise ValueError(f"Die Dokumentliste ist unvollständig: {len(documents)} von {hits}.")
    identifiers = [document["id"] for document in documents]
    if len(set(identifiers)) != len(identifiers):
        raise ValueError("Die Dokumentliste enthält eine Dokumentnummer mehrfach.")
    return documents, pages


def document_metadata(reference):
    metadata = reference["Data"]["Metadaten"]
    technical = metadata["Technisch"]
    general = metadata.get("Allgemein", {})
    law = metadata["Bundesrecht"]
    brkons = law["BrKons"]
    urls = reference["Data"]["Dokumentliste"]["ContentReference"]["Urls"]["ContentUrl"]
    if isinstance(urls, dict):
        urls = [urls]
    xml_urls = [entry["Url"] for entry in urls if entry["DataType"] == "Xml"]
    if len(xml_urls) != 1:
        raise ValueError(f'Keine eindeutige XML-Adresse für {technical["ID"]}.')
    return {
        "id": technical["ID"],
        "xmlUrl": xml_urls[0],
        "eli": brkons.get("Eli", law.get("Eli", "")),
        "dokumentUrl": general.get("DokumentUrl", ""),
        "geaendert": general.get("Geaendert", ""),
        "kurztitel": law["Kurztitel"],
        "abkuerzung": brkons.get("Abkuerzung", ""),
        "gesetzesnummer": brkons.get("Gesetzesnummer", ""),
        "dokumenttyp": brkons.get("Dokumenttyp", ""),
        "paragraph": brkons.get("ArtikelParagraphAnlage", ""),
        "paragraphnummer": brkons.get("Paragraphnummer", ""),
        "paragraphbuchstabe": brkons.get("Paragraphbuchstabe", ""),
        "inKraftVon": brkons.get("Inkrafttretensdatum", ""),
        "inKraftBis": brkons.get("Ausserkrafttretensdatum", ""),
        "kundmachungsorgan": brkons.get("Kundmachungsorgan", ""),
        "novelle": {
            "organ": brkons.get("NovellenPublikationsorgan", ""),
            "nummer": brkons.get("NovellenBgblnummer", ""),
            "beziehung": brkons.get("NovellenBeziehung", ""),
        },
    }


def capture_documents(documents, target):
    """Alle RIS-XML-Dokumente der Liste abrufen und protokollieren."""
    records = {}
    total = len(documents)

    def download(metadata):
        data, headers = fetch(metadata["xmlUrl"])
        return metadata, data, headers

    with ThreadPoolExecutor(max_workers=WORKERS) as pool:
        for index, (metadata, data, headers) in enumerate(pool.map(download, documents), start=1):
            path = target / f"{metadata['id']}.xml"
            path.write_bytes(data)
            records[metadata["id"]] = {
                **metadata,
                "path": relative(path),
                "sha256": sha256(data),
                "bytes": len(data),
                "retrievedAt": now(),
                "httpDate": headers["date"],
                "lastModified": headers["lastModified"],
                "etag": headers["etag"],
                "contentType": headers["contentType"],
            }
            if index % 100 == 0 or index == total:
                log(f"  Dokument {index} von {total}")
    return [records[metadata["id"]] for metadata in documents]


def aggregate_digest(records):
    """Prüfsumme über die geordneten Dokument-Prüfsummen des gesamten Abrufs."""
    payload = "".join(f"{record['id']}\t{record['sha256']}\n" for record in records)
    return sha256(payload.encode("utf-8"))


def capture_id(abkuerzung, fassung_vom):
    """Kennung eines Abrufs: Quelle, Abkürzung ohne Leerzeichen und Stichtag."""
    compact = re.sub(r"[^a-z0-9]", "", abkuerzung.lower())
    if not compact:
        raise ValueError("Die Abkürzung darf nicht leer sein.")
    return f"ris-brkons-{compact}-{fassung_vom.replace('-', '')}"


def relative(path, base=ROOT):
    """Pfad relativ zum Projekt; Abrufe außerhalb des Projekts bleiben erkennbar."""
    try:
        return path.relative_to(base).as_posix()
    except ValueError:
        return os.path.relpath(path, base)


def capture(gesetzesnummer, abkuerzung, fassung_vom, destination, kundmachungsorgan):
    """Gesamten Fassungsverlauf sowie die Dokumentliste der Fassung vom Stichtag abrufen."""
    version_data, _ = fetch(f"{API}/version")
    (destination / "api").mkdir(parents=True, exist_ok=False)
    (destination / "api/version.json").write_bytes(version_data)
    log("  API-Version gespeichert")
    (destination / "fassung").mkdir()
    (destination / "historie").mkdir()
    current, current_pages = capture_list(gesetzesnummer, fassung_vom, destination / "fassung")
    history, history_pages = capture_list(gesetzesnummer, None, destination / "historie")
    numbers = {document["gesetzesnummer"] for document in history}
    if numbers != {gesetzesnummer}:
        raise ValueError(f"Die Dokumentliste enthält fremde Gesetzesnummern: {sorted(numbers)}")
    history_ids = {document["id"] for document in history}
    current_ids = {document["id"] for document in current}
    if not current_ids <= history_ids:
        raise ValueError("Die Fassung enthält Dokumente, die im Fassungsverlauf fehlen.")
    dated = {document["id"] for document in history if in_force_on(document, fassung_vom)}
    if dated != current_ids:
        raise ValueError("Die Zeitgrenzen des Fassungsverlaufs bilden die Fassung vom Stichtag nicht ab: "
                         f"nur Zeitgrenzen {sorted(dated - current_ids)[:5]}, nur Fassung {sorted(current_ids - dated)[:5]}")
    for document in history:
        document["inFassung"] = document["id"] in current_ids
    records = capture_documents(history, destination)
    # Eingefügte Paragraphen nennen das Kundmachungsorgan ihrer Einführungsnovelle,
    # nicht die Stammfassung. Die Verteilung wird festgehalten und nicht erzwungen.
    organs = {}
    for document in history:
        organ = document["kundmachungsorgan"].split(" zuletzt geändert")[0]
        organs[organ] = organs.get(organ, 0) + 1
    if organs.get(kundmachungsorgan, 0) == 0:
        raise ValueError(f"Die Stammfassung {kundmachungsorgan} fehlt in der Dokumentliste.")
    capture_record = {
        "schemaVersion": 2,
        "provider": "RIS – Rechtsinformationssystem des Bundes, OGD-RIS API",
        "application": "BrKons",
        "apiVersion": json.loads(version_data)["OgdSearchResult"]["Version"],
        "gesetzesnummer": gesetzesnummer,
        "abkuerzung": abkuerzung,
        "fassungVom": fassung_vom,
        "kundmachungsorgan": kundmachungsorgan,
        "kundmachungsorgane": dict(sorted(organs.items())),
        "kurztitel": current[0]["kurztitel"] if current else "",
        "documents": len(records),
        "fassungDocuments": len(current),
        "fassungAggregateSha256": aggregate_digest([record for record in records if record["inFassung"]]),
        "aggregateSha256": aggregate_digest(records),
        "fassungPages": current_pages,
        "historyPages": history_pages,
        "version": {"path": relative(destination / "api/version.json"),
                    "url": f"{API}/version", "sha256": sha256(version_data), "bytes": len(version_data)},
        "records": records,
    }
    (destination / "capture.json").write_text(
        json.dumps(capture_record, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    return capture_record


LAW_TYPES = {"BG": "Bundesgesetz", "V": "Verordnung", "K": "Kundmachung"}


def write_manifest_entry(capture_record, law_type=None):
    """Den Abruf als Normenstand in das Manifest eintragen."""
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {
        "schemaVersion": 1, "normSet": "", "sources": []}
    destination = (ROOT / capture_record["records"][0]["path"]).parent
    source_id = capture_id(capture_record['abkuerzung'], capture_record['fassungVom'])
    if any(source["id"] == source_id for source in manifest["sources"]):
        raise ValueError(f"Der Abruf {source_id} ist bereits im Manifest verzeichnet.")
    capture_path = destination / "capture.json"
    records = capture_record["records"]
    in_force = [record for record in records if record["inFassung"]]
    organs = {}
    for record in in_force:
        organ = record["kundmachungsorgan"].split(" zuletzt geändert")[0]
        organs[organ] = organs.get(organ, 0) + 1
    entry = {
        "id": source_id,
        "role": "normative_source",
        "provider": capture_record["provider"],
        "application": "Bundesrecht konsolidiert (BrKons)",
        "apiVersion": capture_record["apiVersion"],
        "lawType": law_type or "",
        "lawTypeText": LAW_TYPES.get(law_type or "", ""),
        "law": capture_record["kurztitel"],
        "abbreviation": capture_record["abkuerzung"],
        "gesetzesnummer": capture_record["gesetzesnummer"],
        "stammfassung": capture_record["kundmachungsorgan"],
        "kundmachungsorganeDerFassung": dict(sorted(organs.items())),
        "fassungVom": capture_record["fassungVom"],
        "consolidation": "rechtlich unverbindliche konsolidierte Fassung; Information, nicht rechtlich verbindlich",
        "documents": capture_record["documents"],
        "fassungDocuments": capture_record["fassungDocuments"],
        "aggregateSha256": capture_record["aggregateSha256"],
        "fassungAggregateSha256": capture_record["fassungAggregateSha256"],
        "path": relative(capture_path),
        "sha256": sha256(capture_path.read_bytes()),
        "retrievedAt": records[0]["retrievedAt"],
        "directory": relative(destination),
        "temporalApplicability": f"Dokumente mit Inkrafttreten bis {capture_record['fassungVom']} "
                                 "und ohne Außerkrafttreten bis dahin; Übergangsrecht bleibt Einzelfallfrage",
        "documentationSourceId": "ogd-ris-api-handbuch-v2_6",
    }
    manifest["sources"].append(entry)
    if not manifest["normSet"]:
        manifest["normSet"] = source_id  # Der Normenstand des Modells wird ausdrücklich gesetzt; der erste Abruf ist nicht maßgeblich.
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return entry


def load_capture(source):
    path = ROOT / source["path"]
    data = path.read_bytes()
    if sha256(data) != source["sha256"]:
        raise ValueError(f'Abweichende SHA-256-Prüfsumme für {source["id"]}.')
    return json.loads(data.decode("utf-8"))


def verify(manifest):
    sources = {item["id"]: item for item in manifest["sources"]}
    checked = 0
    for source in sources.values():
        data = (ROOT / source["path"]).read_bytes()
        if sha256(data) != source["sha256"]:
            raise ValueError(f'Abweichende SHA-256-Prüfsumme für {source["id"]}.')
        checked += 1
    norm_sets = [item["id"] for item in manifest["sources"] if item["role"] == "normative_source"]
    if manifest["normSet"] not in norm_sets:
        raise ValueError("Der Normenstand des Manifests ist keine verzeichnete normative Quelle.")
    for source_id in norm_sets:
        source = sources[source_id]
        capture_record = load_capture(source)
        records = capture_record["records"]
        if len(records) != source["documents"] or len(records) != capture_record["documents"]:
            raise ValueError(f'Dokumentanzahl weicht für {source_id} ab.')
        if aggregate_digest(records) != source["aggregateSha256"]:
            raise ValueError(f'Der Sammelhash weicht für {source_id} ab.')
        in_force = [record for record in records if record["inFassung"]]
        if (len(in_force) != source["fassungDocuments"]
                or aggregate_digest(in_force) != source["fassungAggregateSha256"]):
            raise ValueError(f'Der Sammelhash der Fassung weicht für {source_id} ab.')
        directory = ROOT / source["directory"]
        listed = [Path(record["path"]).name for record in records]
        stored = sorted(path.name for path in directory.glob("*.xml"))
        if stored != sorted(listed):
            raise ValueError(f'Die archivierten XML-Dateien weichen von der Dokumentliste ab ({source_id}).')
        listed_ids = set()
        for group, expected in (("fassungPages", source["fassungDocuments"]),
                                ("historyPages", source["documents"])):
            group_ids = []
            for page in capture_record[group]:
                data = (ROOT / page["path"]).read_bytes()
                if sha256(data) != page["sha256"]:
                    raise ValueError(f'Abweichende Prüfsumme der Dokumentliste {page["path"]}.')
                result = json.loads(data)["OgdSearchResult"]["OgdDocumentResults"]
                references = result["OgdDocumentReference"]
                if len(references) != page["documents"]:
                    raise ValueError(f'Dokumentzahl der Seite weicht ab: {page["path"]}.')
                group_ids.extend(reference["Data"]["Metadaten"]["Technisch"]["ID"] for reference in references)
            if len(group_ids) != expected or len(set(group_ids)) != expected:
                raise ValueError(f'Die Dokumentliste {group} ist für {source_id} unvollständig.')
            if group == "fassungPages":
                listed_ids = set(group_ids)
        dated_ids = {record["id"] for record in records if in_force_on(record, source["fassungVom"])}
        if listed_ids != dated_ids or listed_ids != {record["id"] for record in in_force}:
            raise ValueError(f'Die Fassungsliste weicht von den Zeitgrenzen des Fassungsverlaufs ab ({source_id}).')
        version = capture_record["version"]
        if sha256((ROOT / version["path"]).read_bytes()) != version["sha256"]:
            raise ValueError(f'Abweichende Prüfsumme der API-Versionsantwort ({source_id}).')
        for record in records:
            data = (ROOT / record["path"]).read_bytes()
            if sha256(data) != record["sha256"] or len(data) != record["bytes"]:
                raise ValueError(f'Abweichendes Dokument {record["id"]} in {source_id}.')
            root = ET.fromstring(data)
            if root.tag != f"{NAMESPACE}risdok":
                raise ValueError(f'Kein RIS-Dokument: {record["id"]}.')
            fields = metadata_fields(root)
            if fields.get("artikel_anlage") != record["paragraph"]:
                raise ValueError(f'Paragrafenbezeichnung weicht ab: {record["id"]}.')
            # Die 2015 konvertierten Dokumente führen Dokumentnummer und Gesetzesnummer
            # nicht im Kopf; bei den später konvertierten sind beide vorhanden.
            for field, expected in (("doknr", record["id"]), ("gesnr", source["gesetzesnummer"])):
                if field in fields and fields[field] != expected:
                    raise ValueError(f'{field} im XML weicht ab: {record["id"]}.')
        print(f'{source_id}: {len(records)} RIS-XML-Dokumente, davon {len(in_force)} in der Fassung vom '
              f'{source["fassungVom"]}, {len(capture_record["fassungPages"])} Fassungslisten und '
              f'{len(capture_record["historyPages"])} Verlaufslisten geprüft.')
    print(f"{checked} archivierte Dateien geprüft.")


def metadata_fields(root):
    """Kopfdaten eines RIS-Dokuments (Kurztitel, §/Artikel/Anlage, Dokumentnummer)."""
    fields = {}
    for absatz in root.iter(f"{NAMESPACE}absatz"):
        key = absatz.get("ct")
        if key and absatz.get("typ") == "erltext":
            fields.setdefault(key, normalized(absatz))
    return fields


def normalized(element):
    return " ".join("".join(element.itertext()).split())


def compare_snapshots(old_records, new_records):
    """Fassungen zweier Abrufe je Paragraph vergleichen; dazu neue Einträge im Verlauf."""
    old = {record["paragraph"]: record for record in old_records if record["inFassung"]}
    new = {record["paragraph"]: record for record in new_records if record["inFassung"]}
    old_ids = {record["id"] for record in old_records}
    return {
        "oldTotal": len(old), "newTotal": len(new),
        "same": len([label for label in new if label in old and old[label]["sha256"] == new[label]["sha256"]]),
        "changed": sorted(label for label in new if label in old and old[label]["sha256"] != new[label]["sha256"]),
        "added": sorted(label for label in new if label not in old),
        "removed": sorted(label for label in old if label not in new),
        "newVersions": sorted((record["paragraph"], record["id"], record["inKraftVon"])
                              for record in new_records if record["id"] not in old_ids),
    }


def render_labels(labels, limit=60):
    shown = sorted(labels, key=lambda label: (len(label), label))[:limit]
    return ", ".join(shown) + (" …" if len(labels) > limit else "")


def refresh(manifest, stichtag, only, report_path):
    """Quellenarchiv aktualisieren: am Stichtag neu abrufen, mit der gespeicherten Fassung vergleichen
    und eine neuere Fassung als eigenen Abruf archivieren. Der Normenstand des Modells bleibt unverändert."""
    needle = only.lower().replace(" ", "") if only else None
    sources = [item for item in manifest["sources"]
               if item["role"] == "normative_source" and (needle is None or item["id"] == only
                                                          or item["abbreviation"].lower().replace(" ", "") == needle)]
    if not sources:
        raise ValueError("Keine normative Quelle ausgewählt.")
    lines = [f"# Quellenabgleich vom {stichtag}", "",
             "Abruf über die OGD-RIS API (BrKons) am Stichtag, verglichen mit der gespeicherten Fassung. "
             "Der Normenstand des Modells wird dadurch nicht geändert.", ""]
    changed_any = False
    for source in sources:
        lines += [f"## {source['abbreviation']} ({source['id']})", ""]
        if source["fassungVom"] == stichtag:
            lines += [f"Die gespeicherte Fassung trägt bereits den Stichtag {stichtag}. "
                      "Erneuter Abruf aller Dokumente der Fassung zum Vergleich.", ""]
            with tempfile.TemporaryDirectory() as scratch:
                record = capture(source["gesetzesnummer"], source["abbreviation"], stichtag,
                                 Path(scratch), source.get("stammfassung", source.get("kundmachungsorgan", "")))
                stored = load_capture(source)["records"]
                result = compare_snapshots(stored, record["records"])
            byte_equal = (not result["changed"] and not result["added"] and not result["removed"]
                          and result["same"] == result["newTotal"] == result["oldTotal"])
            lines += [f"- {result['newTotal']} Dokumente der Fassung abgerufen: {result['same']} bytegleich, "
                      f"{len(result['changed'])} abweichend, {len(result['added'])} neu, {len(result['removed'])} entfernt.",
                      f"- Neue Einträge im Fassungsverlauf: {len(result['newVersions'])}."]
            for key, title in (("changed", "Abweichend"), ("added", "Neu in der Fassung"), ("removed", "Nicht mehr in der Fassung")):
                if result[key]:
                    lines.append(f"- {title}: {render_labels(result[key])}")
            if result["newVersions"]:
                lines.append("- Neue Fassungen im Verlauf: " + "; ".join(
                    f"{label} ab {day}" for label, _, day in result["newVersions"][:30]))
            lines += ["", ("**Ergebnis:** Der gespeicherte Abruf ist mit dem RIS bytegleich." if byte_equal
                           else "**Ergebnis:** Der Abruf weicht vom gespeicherten Stand ab; der gespeicherte Abruf bleibt maßgeblich, "
                                "die Abweichung ist zu prüfen."), ""]
            changed_any = changed_any or not byte_equal
            continue
        if stichtag < source["fassungVom"]:
            lines += [f"Der Stichtag {stichtag} liegt vor der gespeicherten Fassung vom {source['fassungVom']}; kein Abruf.", ""]
            continue
        new_id = capture_id(source["abbreviation"], stichtag)
        destination = ROOT / "sources/originals" / new_id
        if destination.exists() or any(item["id"] == new_id for item in manifest["sources"]):
            lines += [f"Ein Abruf {new_id} existiert bereits; kein erneuter Abruf.", ""]
            continue
        destination.mkdir(parents=True)
        record = capture(source["gesetzesnummer"], source["abbreviation"], stichtag, destination,
                         source.get("stammfassung", source.get("kundmachungsorgan", "")))
        entry = write_manifest_entry(record, source.get("lawType"))
        entry["replacesForReview"] = source["id"]
        manifest["sources"] = [item for item in manifest["sources"] if item["id"] != entry["id"]] + [entry]
        MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        result = compare_snapshots(load_capture(source)["records"], record["records"])
        lines += [f"Neuer Abruf {new_id} archiviert und im Manifest verzeichnet; der Normenstand des Modells bleibt "
                  f"{manifest['normSet']}. Der neue Abruf ist ein Prüfkandidat; der Wechsel erfolgt erst nach Durchsicht "
                  "(normSet im Manifest und die Bindung im Report).", "",
                  f"- Dokumente der Fassung: {result['oldTotal']} (alt) gegenüber {result['newTotal']} (neu), "
                  f"{result['same']} bytegleich.",
                  f"- Abweichend: {render_labels(result['changed']) if result['changed'] else 'keine'}",
                  f"- Neu in der Fassung: {render_labels(result['added']) if result['added'] else 'keine'}",
                  f"- Nicht mehr in der Fassung: {render_labels(result['removed']) if result['removed'] else 'keine'}",
                  f"- Neue Fassungen im Verlauf: {len(result['newVersions'])}", ""]
        changed_any = changed_any or bool(result["changed"] or result["added"] or result["removed"])
    text = "\n".join(lines)
    if report_path is not None:
        Path(report_path).write_text(text + "\n", encoding="utf-8")
    print(text)
    return 1 if changed_any else 0


def register_evidence(args):
    """Eine weitere archivierte Datei (Dokumentation, Verkündungsoriginal) im Manifest verzeichnen."""
    path = args.file.resolve()
    if not path.is_relative_to(ROOT):
        raise ValueError("Die Datei liegt außerhalb des Projekts.")
    data = path.read_bytes()
    if args.url:
        online, _ = fetch(args.url)
        if online != data:
            raise ValueError("Die Datei weicht vom aktuellen Abruf der angegebenen Adresse ab.")
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {
        "schemaVersion": 1, "normSet": "", "sources": []}
    if any(source["id"] == args.id for source in manifest["sources"]):
        raise ValueError(f"Die Quelle {args.id} ist bereits verzeichnet.")
    manifest["sources"].append({
        "id": args.id,
        "role": args.role,
        "title": args.title,
        "url": args.url,
        "path": relative(path),
        "retrievedAt": args.retrieved_at or now(),
        "sha256": sha256(data),
        "bytes": len(data),
        "mediaType": args.media_type,
        "purpose": args.purpose,
    })
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    evidence_command = commands.add_parser("evidence", help="Eine weitere archivierte Datei im Manifest verzeichnen")
    evidence_command.add_argument("--id", required=True)
    evidence_command.add_argument("--role", required=True, help="z. B. origin_evidence, gazette_original")
    evidence_command.add_argument("--title", required=True)
    evidence_command.add_argument("--file", type=Path, required=True)
    evidence_command.add_argument("--url", help="Adresse, deren aktueller Abruf bytegleich sein muss")
    evidence_command.add_argument("--retrieved-at", help="Abrufzeitpunkt JJJJ-MM-TTThh:mm:ssZ")
    evidence_command.add_argument("--media-type", required=True)
    evidence_command.add_argument("--purpose", required=True)
    capture_command = commands.add_parser("capture", help="Eine Fassung über die OGD-RIS API neu archivieren")
    capture_command.add_argument("--gesetz", required=True, help="Gesetzesnummer im RIS")
    capture_command.add_argument("--abkuerzung", required=True)
    capture_command.add_argument("--fassung-vom", required=True, help="Stichtag JJJJ-MM-TT")
    capture_command.add_argument("--kundmachungsorgan", required=True, help="Stammfassung, z. B. JGS Nr. 946/1811")
    capture_command.add_argument("--typ", choices=sorted(LAW_TYPES), help="BG, V oder K")
    capture_command.add_argument("--destination", type=Path, default=ROOT / "sources/originals")
    verify_command = commands.add_parser("verify", help="Prüfsummen, Dokumentnummern und Metadaten im Offline-Archiv prüfen")
    verify_command.add_argument("--demo", type=Path, help="JSON-Bericht der Auswertung; prüft zusätzlich Regel- und Fallbezüge")
    refresh_command = commands.add_parser("refresh", help="Quellenarchiv aktualisieren: RIS erneut abrufen und mit der Fassung vergleichen")
    refresh_command.add_argument("--stichtag", help="Tag der abzurufenden Fassung JJJJ-MM-TT; heute, wenn nicht angegeben")
    refresh_command.add_argument("--only", help="Abkürzung oder Kennung einer normativen Quelle")
    refresh_command.add_argument("--report", type=Path, help="Vergleichsbericht als Markdown")
    args = parser.parse_args()
    try:
        if args.command == "capture":
            if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", args.fassung_vom):
                raise ValueError("Der Fassungsstichtag hat die Form JJJJ-MM-TT.")
            name = capture_id(args.abkuerzung, args.fassung_vom)
            destination = args.destination / name
            destination.mkdir(parents=True, exist_ok=False)
            log(f"Abruf {name}")
            capture_record = capture(args.gesetz, args.abkuerzung, args.fassung_vom, destination,
                                     args.kundmachungsorgan)
            entry = write_manifest_entry(capture_record, args.typ)
            print(f"{entry['id']}: {entry['documents']} Dokumente archiviert, "
                  f"Sammelhash {entry['aggregateSha256']}.")
        elif args.command == "evidence":
            register_evidence(args)
        elif args.command == "refresh":
            manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
            stichtag = args.stichtag or datetime.now(timezone.utc).date().isoformat()
            if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", stichtag):
                raise ValueError("Der Stichtag hat die Form JJJJ-MM-TT.")
            return refresh(manifest, stichtag, args.only, args.report)
        else:
            manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
            verify(manifest)
            if manifest.get("sections"):
                import statements
                demo = None if args.demo is None else json.loads(args.demo.read_text(encoding="utf-8"))
                statements.check_statements(manifest, demo)
    except (OSError, ValueError, KeyError, ET.ParseError) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
