"""Quellenbindung von Aussagen: Fundstelle im RIS-XML, Regel- und Fallbezug des Lean-Berichts."""

import json
from collections import defaultdict
from pathlib import Path

import ris_xml

ROOT = Path(__file__).resolve().parents[1]


def statement_index(manifest):
    """Aussagen aller Abschnitte, eindeutig nach Kennung."""
    index = {}
    for section in manifest.get("sections", []):
        for statement in section["statements"]:
            if statement["id"] in index:
                raise ValueError(f'Doppelte Aussagenkennung {statement["id"]}.')
            index[statement["id"]] = (section, statement)
    return index


def demo_links(demo):
    """Regeln und Theoreme des Berichts je Aussage sowie die Fälle, die sie zitieren."""
    rules, theorems = defaultdict(set), defaultdict(set)
    for rule in demo["rules"]:
        for source in rule["sources"]:
            rules[source].add(rule["ruleId"])
            theorems[source].update(rule["theorems"])
    cases = defaultdict(set)
    for case in demo["cases"] + demo["lotCases"] + demo["leaseCases"] + demo["certificateCases"] + demo["signatureCases"] + demo["deadlineCases"] + demo["suitabilityCases"]:
        for source in case["sources"]:
            cases[source].add(case["id"])
    return rules, theorems, cases


def check_statements(manifest, demo=None):
    """Fundstellen, Regelbindung und Schwellenwert-Tabelle gegen die Archivdateien prüfen."""
    index = statement_index(manifest)
    sources = {item["id"]: item for item in manifest["sources"]}
    documents = {}
    if demo is not None:
        rules, theorems, cases = demo_links(demo)
    modeled = 0
    for identity, (section, statement) in index.items():
        source = sources[section["sourceId"]]
        record = next((r for r in load_records(source) if r["id"] == section["documentId"]), None)
        if record is None or record["sha256"] != section["fileSha256"]:
            raise ValueError(f'Die Dokumentbindung für {ris_xml.place(section["paragraph"])} weicht vom Archiv ab ({identity}).')
        path = ROOT / record["path"]
        if section["documentId"] not in documents:
            documents[section["documentId"]] = ris_xml.parse(path.read_bytes())
        document = documents[section["documentId"]]
        if ris_xml.normalized(document["fields"].get("artikel_anlage", "")) != ris_xml.place(section["paragraph"]):
            raise ValueError(f'Dokument {section["documentId"]} ist nicht {ris_xml.place(section["paragraph"])}.')
        if not ris_xml.matches_excerpt(document, statement):
            raise ValueError(f'Quellausschnitt fehlt für {identity}.')
        links = statement["formalizationLinks"]
        if demo is not None:
            if set(links["leanRules"]) != rules[identity]:
                raise ValueError(f'Regelbindung weicht für {identity}: Manifest {sorted(links["leanRules"])}, '
                                 f'Bericht {sorted(rules[identity])}.')
            if set(links["leanTheorems"]) != theorems[identity]:
                raise ValueError(f'Theorembindung weicht für {identity}.')
            if set(links["caseIds"]) != cases[identity]:
                raise ValueError(f'Fallbindung weicht für {identity}.')
            if statement["status"] == "modeled" and not links["leanRules"]:
                raise ValueError(f'Für die modellierte Aussage {identity} fehlt eine Regel.')
            if statement["status"] == "documented" and links["leanRules"]:
                raise ValueError(f'Die nur dokumentierte Aussage {identity} ist an Regeln gebunden.')
        if statement["status"] == "modeled":
            modeled += 1
    if demo is not None:
        cited = set().union(*(rule["sources"] for rule in demo["rules"]))
        if cited - index.keys():
            raise ValueError(f'Der Bericht zitiert unbekannte Aussagen: {sorted(cited - index.keys())}.')
        check_thresholds(index, demo)
    print(f"{len(index)} Aussagen in {len({s['paragraph'] for s, _ in index.values()})} Paragraphen geprüft, "
          f"{modeled} modelliert.")


MONTHS = ["Jänner", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober",
          "November", "Dezember"]


def amount_forms(amount):
    text = f"{int(amount):,}".replace(",", " ")
    return {text, text.replace(" ", "\u202f"), text.replace(" ", "\u00a0")}


def check_thresholds(index, demo):
    """Jeden Betrag der Schwellenwert-Tabelle mit dem Wortlaut der zitierten Quellen abgleichen:
    Der Betrag muss in einer zitierten Aussage stehen, der Anwendungstag in einer anderen
    oder derselben (Formen: 1.1.2026 oder 1. Jänner 2026). Beim Gesetzestext genügt der Betrag."""
    for fact in demo["thresholds"]:
        excerpts = [ris_xml.normalized(index[source][1]["excerpt"]) for source in fact["sources"]]
        if not any(form in excerpt for form in amount_forms(fact["amount"]) for excerpt in excerpts):
            raise ValueError(f'Betrag {fact["amount"]} fehlt in den Quellausschnitten zu {fact["name"]} '
                             f'{fact["validFrom"]}.')
        if fact["statutory"]:
            continue
        day, month, year = int(fact["validFrom"][8:10]), int(fact["validFrom"][5:7]), fact["validFrom"][0:4]
        forms = {f"ab {day}.{month}.{year}", f"ab {day}. {MONTHS[month - 1]} {year}"}
        if not any(form in excerpt for form in forms for excerpt in excerpts):
            raise ValueError(f'Anwendungstag {fact["validFrom"]} fehlt in den Quellausschnitten zu '
                             f'{fact["name"]}.')


def load_records(source):
    capture = json.loads((ROOT / source["path"]).read_text(encoding="utf-8"))
    return capture["records"]
