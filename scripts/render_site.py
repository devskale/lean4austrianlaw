#!/usr/bin/env python3
"""Statische Website aus den Berichten erzeugen.

Schreibt die Startseite (`docs/site/index.html`) mit den Rechnern aus `scripts/rechner.js` und `scripts/mietrechner.js`, die
Belegseite (`belege.html`) und die Dokumentationsseiten, alle ohne Fremdabhängigkeiten. Alle Zahlen stammen aus `reports/demo.json`, den Inventarberichten,
dem Axiomprotokoll und dem Quellenmanifest.
"""

import html
import json
import re
import sys
from pathlib import Path

import ris_xml
from fetch_sources import slug as file_slug
from site_markdown import PAGES, REPO, link, markdown
from site_parts import (badge, card, case_table, chain_figure, day, e, euro, fold, meter, outcome_bar, page, reasons, step_chart,
                        table)

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "docs/site/index.html"
CSS = (ROOT / "scripts/site.css").read_text(encoding="utf-8")


def doc_pages(css):
    """Dokumentation als Seiten der Website; am Rand alle Dokumente und die Abschnitte des geöffneten."""
    written = []
    for path, (target, label) in PAGES.items():
        source = ROOT / path
        if not source.exists():
            continue
        body = markdown(source.read_text(encoding="utf-8"), source.parent.relative_to(ROOT).as_posix())
        if path == "docs/methodik.md":
            body = re.sub(r"(<h2[^>]*>2\. Die Vertrauenskette</h2>)", lambda m: m.group(1) + chain_figure(), body, count=1)
        title = re.search(r"<h1[^>]*>(.*?)</h1>", body)
        heading = html.unescape(re.sub("<[^>]+>", "", title.group(1))) if title else label
        sections = "".join(f'<li><a href="#{mark}">{re.sub("<[^>]+>", "", text)}</a></li>'
                           for mark, text in re.findall(r'<h2 id="([^"]+)">(.*?)</h2>', body))
        side = "<p>Dokumentation</p><ul>" + "".join(
            f'<li><a href="{other}"{" aria-current=page" if other == target else ""}>{e(name)}</a>'
            + (f"<ul>{sections}</ul>" if other == target and sections else "") + "</li>"
            for other, name in PAGES.values()) + "</ul>"
        footer = (f'Quelle dieser Seite: <a href="{REPO}/{e(path)}"><code>{e(path)}</code></a> im Repository.')
        (TARGET.parent / target).write_text(page(target, f"{heading} – AustrianLegalLean", css, body, footer, side),
                                            encoding="utf-8")
        written.append(target)
    return written


watch_list = "".join(
    f'<li><a href="{e(link)}">{e(name)}</a>: {e(text)}</li>' for name, link, text in [
        ("Legalese / L4", "https://legalese.com/",
         "Quelloffene Sprache L4 für Gesetze und Verträge als ausführbare Regeln, mit Web-IDE und Ausgabe als MCP-Werkzeug oder REST-API."),
        ("Legal exploits may emerge at scale", "https://www.felixringe.com/legal-exploits/",
         "Essay von Felix Ringe und Linus Folkerts (28.10.2026): Sprachmodelle finden Schwachstellen im deutschen Recht in großer Zahl, etwa eine Verordnungsänderung ohne Angabe ihrer Rechtsgrundlage."),
        ("offenesrecht.at", "https://offenesrecht.at",
         "Plattform mit Rechtsvorschriften aus dem RIS, Kommentaren, Änderungsvorschlägen und einer Law-as-Codierung in Lean; lesender API-Zugang frei."),
        ("lean4germanlaw", "https://github.com/lukaskawerau/lean4germanlaw",
         "Schwesterprojekt für das deutsche BGB, Vorbild für Quellenbindung, Inventur und Axiomprüfung."),
        ("lexifina.com", "https://lexifina.com/",
         "Legal-AI-Produkt; \"Global law\" hält Rechtsvorschriften mit Änderungsgeschichte in Git, darunter ein Österreich-Ordner mit Bundesrecht und Rechtsprechung aus dem RIS; dazu Lean-Fassungen des US-Bundesrechts und anderer Rechte (CC0)."),
    ])

evidence_text = {"yes": "in Anhang III genannt", "no": "übriger Auftraggeber",
                 "unknown": "ungeklärte Auftraggeberkategorie", "disputed": "strittige Auftraggeberkategorie"}


def load(name, default):
    path = ROOT / name
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else default


def location(statement):
    """Fundstelle einer Aussage in der Notation des Gesetzes."""
    absatz = statement.get("absatz")
    if absatz == "fn":
        return "Fußnoten"
    parts = []
    if absatz:
        parts.append(f"Abs. {absatz}")
    if statement.get("satz"):
        parts.append(f"Satz {statement['satz']}")
    if statement.get("nummer"):
        parts.append(f"Z. {statement['nummer']}")
    if statement.get("buchstabe"):
        parts.append(f"lit. {statement['buchstabe']})")
    return ", ".join(parts) or "–"


def badge_status(status):
    if status == "modeled":
        return '<span class="badge unter">modelliert</span>'
    return '<span class="badge documented">nur dokumentiert</span>'


def statements_section(manifest):
    """Aussagen mit Fundstelle, Zitat, Status, Regel- und Fallbezug."""
    blocks = []
    for section in manifest.get("sections", []):
        law = next((item["abbreviation"] for item in manifest["sources"] if item["id"] == section["sourceId"]), "")
        rows = []
        for statement in section["statements"]:
            links = statement.get("formalizationLinks", {})
            cases = links.get("caseIds", [])
            cases_cell = f"{len(cases)}" if cases else "–"
            if cases:
                cases_cell = f'<span title="{e(", ".join(cases))}">{len(cases)}</span>'
            premises = "".join(f'<div class="reason">{e(text)}</div>' for text in statement.get("premises", []))
            rows.append((
                f'<code id="st-{e(statement["id"])}">{e(statement["id"])}</code>',
                e(location(statement)), "„" + e(statement["excerpt"]) + "“",
                badge_status(statement["status"]) + premises,
                e(", ".join(links.get("leanRules", []))) or "–", cases_cell,
            ))
        modeled = sum(1 for statement in section["statements"] if statement["status"] == "modeled")
        blocks.append(fold(
            f'{e(ris_xml.place(section["paragraph"]))} {e(law)}',
            f'<p class="reason">Dokument <code>{e(section["documentId"])}</code></p>'
            + table(["Aussage", "Fundstelle", "Zitat aus dem RIS-XML", "Status und Prämissen", "Regeln", "Fälle"],
                    rows, numeric=(5,)),
            hint=f"{len(rows)} Aussagen · {modeled} modelliert"))
    return "".join(blocks)


def references_section(demo):
    """Querverweise: das Skript sammelt und ordnet ein, Lean prüft die inneren Verweise."""
    rows = []
    for audit in demo.get("references", []):
        report = ROOT / "reports" / f"verweise-{file_slug(audit['law'])}.json"
        kinds = json.loads(report.read_text(encoding="utf-8"))["kinds"]
        dangling = audit["dangling"]
        if dangling:
            cell = "<br>".join(f'<span title="{e(ref["quote"])}">{e(ref["source"])} → § {e(ref["target"])}</span>'
                               for ref in dangling)
        else:
            cell = "keine"
        law, statement = audit["proof"].removeprefix("AustrianLegalLean.Refs.").split(".")
        rows.append((e(audit["law"]), str(audit["inForce"]), str(audit["references"]),
                     f"{kinds.get('external', 0)} / {kinds.get('historic', 0)} / {kinds.get('instruction', 0)}",
                     cell, f"<code>{e(law)}.<wbr>{e(statement)}</code>"))
    return table(["Vorschrift", "geltende Stellen", "innere Verweise", "äußere / zeitliche / Änderung",
                  "ohne Ziel", "Nachweis"], rows, numeric=(1, 2, 3))


def fine_references_section(demo):
    """Querverweise auf Absätze, Ziffern und Buchstaben."""
    report = json.loads((ROOT / "reports/verweise-fein.json").read_text(encoding="utf-8"))
    kinds = {law["law"]: law["kinds"] for law in report["laws"]}
    rows = []
    for audit in demo["fineReferences"]:
        kind = kinds[audit["law"]]
        cell = "<br>".join(f"{e(item['source'])} → {e(item['target'])}" for item in audit["dangling"]) or "keine"
        rows.append((e(audit["law"]), str(audit["references"]),
                     f"{kind.get('external', 0)} / {kind.get('historic', 0)} / {kind.get('instruction', 0)} / {kind.get('commencement', 0)}",
                     cell))
    return table(["Vorschrift", "innere Verweise", "äußere / zeitliche / Änderung / Schlussbestimmung", "ohne Ziel"], rows, numeric=(1, 2))


def proofs_section(demo, axioms):
    """Nachweise mit Axiomabhängigkeit, geordnet nach Regelkatalog."""
    found = re.findall(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", axioms)
    axioms_of = {}
    for name, listed in found:
        axioms_of[name] = [item.strip() for item in listed.split(",")] if listed else []
    listed_rules = {name for rule in demo["rules"] for name in rule["theorems"]}

    def short(name):
        return name[len("AustrianLegalLean."):] if name.startswith("AustrianLegalLean.") else name

    def axioms_cell(name):
        listed = axioms_of.get(name)
        if listed is None:
            return '<span class="reason">nicht im Protokoll</span>'
        return "keine" if not listed else ", ".join(f"<code>{e(item)}</code>" for item in listed)

    blocks = []
    for rule in demo["rules"]:
        rows = [(f"<code>{e(short(name))}</code>", axioms_cell(name)) for name in rule["theorems"]]
        blocks.append(fold(f'Regel <code>{e(rule["ruleId"])}</code>', table(["Nachweis", "Axiome"], rows),
                           hint=f"{len(rows)} Nachweise"))
    rest = sorted((name for name in axioms_of if name not in listed_rules),
                  key=lambda name: (0 if ".Inventory." in name else 1 if "Date." in name else 2, name))
    rows = [(f"<code>{e(short(name))}</code>", axioms_cell(name)) for name in rest]
    blocks.append(fold("Grundlagen und Inventarprüfung", table(["Nachweis", "Axiome"], rows),
                       hint=f"{len(rows)} Nachweise"))
    return "".join(blocks)


def capture_records(item):
    path = ROOT / item["path"]
    return json.loads(path.read_text(encoding="utf-8"))["records"] if path.exists() else []


def history_table(records, paragraph, fassung_vom):
    rows = []
    for record in sorted((r for r in records if r["paragraph"] == paragraph), key=lambda r: (r["inKraftVon"], r["id"])):
        novelle = record.get("novelle") or {}
        change = ""
        if novelle.get("beziehung"):
            change = f'{e(novelle["beziehung"])} {e(novelle["organ"])} {e(novelle["nummer"])}'
        note = ""
        if record["inKraftBis"] and record["inKraftBis"] < record["inKraftVon"]:
            note = '<div class="reason">Außerkrafttreten vor Inkrafttreten (Angabe des RIS)</div>'
        in_force = record["inFassung"]
        rows.append((
            e(day(record["inKraftVon"])), e(day(record["inKraftBis"])) if record["inKraftBis"] else "–",
            ('<span class="badge unter">in der Fassung vom ' + e(day(fassung_vom)) + "</span>")
            if in_force else ('<span class="badge open">künftig</span>' if record["inKraftVon"] > fassung_vom
                              else "frühere Fassung") + note,
            change or "Stammfassung",
            f'<a href="{e(record["dokumentUrl"])}">'
            f'<code>{e(record["id"])}</code></a>',
        ))
    return table(["Inkrafttreten", "Außerkrafttreten", "Stellung", "Änderung", "RIS-Dokument"], rows,
                 numeric=(0, 1))


def history_section(manifest):
    """Fassungsverlauf ausgewählter Paragraphen aus den archivierten Verlaufsdaten."""
    blocks = []
    for item in manifest["sources"]:
        if item["role"] != "normative_source":
            continue
        records = capture_records(item)
        if not records:
            continue
        counts = {}
        for record in records:
            if record["paragraph"] != "§ 0":
                counts[record["paragraph"]] = counts.get(record["paragraph"], 0) + 1
        top = sorted(counts.items(), key=lambda pair: (-pair[1], pair[0]))[:6]
        abbrev = item["abbreviation"]
        blocks.append(
            f"<h3>{e(item['law'])} ({e(abbrev)})</h3>"
            + table(["Meist geänderte Paragraphen", "Fassungen im Verlauf"],
                    [(f"§ {e(key[2:])}" if key.startswith("§ ") else e(key), e(count)) for key, count in top],
                    numeric=(1,)))
        chosen = {
            "BVergG 2018": ["§ 12", "§ 13", "§ 14", "§ 15", "§ 16", "§ 94", "§ 182"],
            "MRG": ["§ 29"],
            "ABGB": ["§ 21", "§ 24", "§ 274", "§ 275", "§ 1503"],
        }.get(abbrev, [])
        for paragraph in chosen:
            if paragraph not in counts:
                continue
            rows_html = history_table(records, paragraph, item["fassungVom"])
            caption = f"§ {e(paragraph[2:])} · {counts[paragraph]} Fassung{'en' if counts[paragraph] != 1 else ''} im Verlauf"
            if counts[paragraph] > 8:
                blocks.append(f"<details><summary>{caption}</summary>{rows_html}</details>")
            else:
                blocks.append(f"<p><strong>{caption}</strong></p>{rows_html}")
    return "".join(blocks)


CALCULATOR_RULE = ["bvergg2018.12.1.1.above-threshold-is-ober", "bvergg2018.12.3.below-threshold-is-unter"]


def calculator_sources(manifest, wanted):
    """Zitat, Fundstelle und RIS-Adresse aller Quellen, die der Rechner nennt."""
    laws = {item["id"]: item for item in manifest["sources"]}
    found = {}
    for section in manifest["sections"]:
        law = laws[section["sourceId"]]
        urls = {record["id"]: record["dokumentUrl"] for record in capture_records(law)}
        for item in section["statements"]:
            if item["id"] not in wanted:
                continue
            place = law["abbreviation"] if law.get("lawType") == "BG" else law.get("stammfassung") or law.get("kundmachungsorgan")
            if item["absatz"] == "fn":
                detail = " Fußnote Anm. " + re.search(r"anm(\d)", item["id"])[1]
            else:
                detail = f" Abs. {item['absatz']}" + (f" Z {item['nummer']}" if item["nummer"] else "")
                detail += f" lit. {item['buchstabe']}" if item.get("buchstabe") else ""
                detail += " (Fassung bis 31.12.2025)" if item["id"].startswith("mrg2009.") else ""
            found[item["id"]] = {
                "zitat": item["excerpt"], "stelle": f"{place} § {section['paragraph']}{detail}",
                "url": urls[section["documentId"]]}
    if wanted - set(found):
        raise ValueError(f"Rechner: Quellen fehlen im Manifest: {sorted(wanted - set(found))}")
    return found


def choice(name, question, options, identity="", help_text="", hidden=False):
    """Frage mit sichtbaren Antworten; `options` sind Wert, Beschriftung und Vorauswahl."""
    answers = "".join(f'<label><input type="radio" name="{name}" value="{value}"{" checked" if chosen else ""}>{e(label)}</label>'
                      for value, label, chosen in options)
    help_html = f'<span class="hilfe">{e(help_text)}</span>' if help_text else ""
    return (f'<fieldset{f" id={identity}" if identity else ""}{" hidden" if hidden else ""}><legend>{e(question)}{help_html}</legend>'
            f'<div class="wahl">{answers}</div></fieldset>')


def calculator_form(data):
    """Formular des Rechners; ohne JavaScript bleibt der Hinweis auf die Tabelle."""
    return f"""<noscript><p>Der Rechner braucht JavaScript. Alle Beträge stehen auch als <a href="#schwellenwerte">Tabelle</a> bereit.</p></noscript>
<div class="rechner">
<form id="rechner-form" hidden autocomplete="off">
{choice("kind", "Was wird beschafft?", [("supplies", "Waren", True), ("services", "Dienstleistung", False), ("works", "Bauleistung", False)])}
{choice("annexXVI", "Fällt die Dienstleistung unter Anhang XVI?", [("no", "nein", True), ("yes", "ja", False), ("unknown", "weiß ich nicht", False)],
        "feld-xvi", "Soziale und andere besondere Dienstleistungen", hidden=True)}
{choice("annexIII", "Ist der Auftraggeber in Anhang III genannt?", [("yes", "ja", False), ("no", "nein", False), ("unknown", "weiß ich nicht", True)],
        "feld-iii", "Zentrale Stellen des Bundes")}
<fieldset><legend>Geschätzter Auftragswert in Euro<span class="hilfe">Ohne Umsatzsteuer. Steht der Wert nicht fest, auch die Obergrenze angeben.</span></legend>
<div class="reihe"><input name="low" inputmode="decimal" value="150 000" aria-label="Auftragswert oder Untergrenze in Euro">
<label>bis <input name="high" inputmode="decimal" aria-label="Obergrenze in Euro, falls der Wert nicht feststeht"></label></div></fieldset>
<fieldset><legend>Stichtag<span class="hilfe">Zeitpunkt der Schätzung (§ 13 Abs. 3)</span></legend>
<div class="reihe"><input name="on" type="date" min="{data['periods'][0]['from']}" aria-label="Stichtag"></div></fieldset>
</form>
<div id="rechner-ergebnis" class="ergebnis" aria-live="polite"></div>
<p class="reason vorbehalt">Keine Rechtsberatung. Gilt für öffentliche Auftraggeber nach dem 2. Teil des BVergG 2018, nicht für Sektorenauftraggeber, Konzessionen und Wettbewerbe.
Bei Losen zählt der Gesamtwert; für kleine Lose gibt es <a href="#lose">Ausnahmen</a>.
Die Beträge kommen aus dem Lean-Modell; der Vergleich im Browser ist an {euro(data['checkedProbes'])} Prüffällen mit Lean abgeglichen.</p>
</div>"""


def lease_calculator_form(data):
    """Formular des Befristungsrechners; ohne JavaScript bleibt der Hinweis auf die Fälle."""
    def options(yes, no, chosen):
        return [(value, label, value == chosen) for value, label in (("yes", yes), ("no", no), ("unknown", "weiß ich nicht"))]
    return f"""<noscript><p>Der Rechner braucht JavaScript. Durchgerechnete Beispiele stehen bei den <a href="#befristung">Mietfällen</a>.</p></noscript>
<div class="rechner">
<form id="mietrechner-form" hidden autocomplete="off">
{choice("dwelling", "Was wird gemietet?", options("Wohnung", "Geschäftsräume", "yes"))}
{choice("written", "Ist die Befristung schriftlich vereinbart?", options("ja", "nein", "yes"))}
{choice("entrepreneur", "Ist der Vermieter Unternehmer?", options("ja", "nein", "unknown"), "feld-unternehmer", "Im Sinn des Konsumentenschutzgesetzes")}
<fieldset><legend>Wann vereinbart?<span class="hilfe">Abschluss oder letzte vertragliche Verlängerung</span></legend>
<div class="reihe"><input name="agreedOn" type="date" min="{data['periods'][0]['from']}" aria-label="Tag der Vereinbarung"></div></fieldset>
<fieldset><legend>Vereinbarte Dauer</legend>
<div class="reihe"><label><input class="kurz" name="years" inputmode="numeric" value="3"> Jahre</label>
<label><input class="kurz" name="months" inputmode="numeric" value="0"> Monate</label></div></fieldset>
</form>
<div id="mietrechner-ergebnis" class="ergebnis" aria-live="polite"></div>
<p class="reason vorbehalt">Keine Rechtsberatung; unsere Lesart ist noch nicht juristisch geprüft. Vorausgesetzt ist, dass § 29 MRG für den Vertrag gilt. Ausgenommen sind nach § 1 Abs. 2 MRG zum Beispiel Häuser mit höchstens zwei Wohnungen, Dienstwohnungen und Ferienwohnungen.
Ob der Vermieter Unternehmer ist, prüft der Rechner nicht. Bei einer Verlängerung zählt nur deren Dauer; war schon die frühere Befristung unwirksam, erfasst er das nicht.
Die Fristen kommen aus dem Lean-Modell; der Vergleich im Browser ist an {euro(data['checkedProbes'])} Prüffällen mit Lean abgeglichen.</p>
</div>"""


def render(demo, manifest, inventories, axioms, as_of):
    cases = demo["cases"]
    lot_cases = demo["lotCases"]
    lots = [lot for case in lot_cases for lot in case["lots"]]
    certain = [case for case in cases if case["finding"]["status"] == "certain"]
    open_cases = [case for case in cases if case["finding"]["status"] == "open"]
    ober = [case for case in certain if case["finding"]["range"] == "ober"]
    unter = [case for case in certain if case["finding"]["range"] == "unter"]
    lot_open = [lot for lot in lots if lot["finding"]["status"] == "open"]
    statements = [statement for section in manifest.get("sections", []) for statement in section["statements"]]
    modeled = [statement for statement in statements if statement["status"] == "modeled"]
    theorems = sorted({name for rule in demo["rules"] for name in rule["theorems"]})
    audited = len(re.findall(r"^'[^']+' (?:does not depend on any axioms|depends on axioms:)", axioms, re.M))
    norm_sets = [item for item in manifest["sources"] if item["role"] == "normative_source"]
    laws = [item for item in norm_sets if item.get("lawType") in ("BG", "LG")]
    notices = [item for item in norm_sets if item.get("lawType") == "K"]
    ordinances = [item for item in norm_sets if item.get("lawType") == "V"]
    source = demo["source"]
    paragraphs = sorted({section["paragraph"] for section in manifest.get("sections", [])
                         if "bvergg2018" in section["sourceId"] and section["paragraph"].isdigit()}, key=int)
    facts = demo["thresholds"]
    checked_facts = len([fact for fact in facts])

    names = {
        "central": "Liefer- und Dienstleistungsaufträge, in Anhang III genannte Auftraggeber (Z 1)",
        "other": "übrige Liefer- und Dienstleistungsaufträge (Z 3)",
        "works": "Bauaufträge (Z 4)",
        "socialServices": "Dienstleistungsaufträge gemäß Anhang XVI (Z 2)",
    }
    def fact_sources(ids):
        """Quellen eines Tabelleneintrags als Kurzverweise auf die Aussagen."""
        labels = []
        for identity in ids:
            if ".fn.anm" in identity:
                labels.append(f'<a href="#st-{e(identity)}">Anm. {identity.split("anm")[1][0]}, § 12</a>')
            elif identity.startswith("kschw"):
                labels.append(f'<a href="#st-{e(identity)}">Kundmachung {identity[5:9]}</a>')
            else:
                labels.append(f'<a href="#st-{e(identity)}"><code>{e(identity.rsplit(".", 1)[-1][:28])}</code></a>')
        return " · ".join(labels)

    threshold_rows = [
        (names[fact["name"]], day(fact["validFrom"]) + (" (Gesetzestext)" if fact["statutory"] else ""),
         euro(fact["amount"]) + " Euro", fact_sources(fact["sources"]))
        for fact in sorted(facts, key=lambda fact: (["central", "other", "works", "socialServices"].index(fact["name"]),
                                                    fact["validFrom"]))]

    def category(case):
        if case["kind"] == "works" or (case["kind"] == "services" and case["socialServices"]):
            return "–"
        return case["annexIIIText"]

    def basis(case):
        notes = sorted({source for source in case["sources"] if ".fn." in source},
                       key=lambda source: (source.rsplit("-", 1)[0], source))
        if not notes:
            return "Gesetzestext 2018"
        return ", ".join(f"Anm. {note.split('anm')[1][0]} ab {note.rsplit('-', 1)[1]}" for note in notes)

    def case_fold(label, tone, subset, opened):
        return fold(f'<span class="badge {tone}">{label}</span> {len(subset)} Fälle', case_table(subset, category, basis),
                    opened=opened, hint="")
    case_rows_html = (
        case_fold("offen", "open", [c for c in cases if c["finding"]["status"] == "open"], True)
        + case_fold("Oberschwellenbereich", "ober", [c for c in cases if c["finding"]["status"] != "open" and c["finding"].get("range") == "ober"], False)
        + case_fold("Unterschwellenbereich", "unter", [c for c in cases if c["finding"]["status"] != "open" and c["finding"].get("range") == "unter"], False))
    lot_ober = [lot for lot in lots if lot["finding"]["range"] == "ober"]
    lot_unter = [lot for lot in lots if lot["finding"]["range"] == "unter"]
    outcome_figure = ('<figure><div class="split">'
                      + outcome_bar(f"{len(cases)} Fälle", len(ober), len(unter), len(open_cases))
                      + outcome_bar(f"{len(lots)} Lose in {len(lot_cases)} Losfällen", len(lot_ober), len(lot_unter), len(lot_open))
                      + '</div><figcaption>Offen bleibt ein Ergebnis, wenn es nicht für jeden in Betracht kommenden Schwellenwert und jeden Wert '
                        'des Intervalls gleich lautet. Die einzelnen Fälle stehen in den Tabellen unter <a href="#faelle">Fälle</a> und <a href="#lose">Lose</a>.</figcaption></figure>')
    step_titles = [("central", "Z 1 · in Anhang III genannte Auftraggeber"), ("other", "Z 3 · übrige Liefer- und Dienstleistungsaufträge"),
                   ("works", "Z 4 · Bauaufträge")]
    step_figure = ('<figure><div class="steps">' + "".join(
        step_chart(title, [fact for fact in facts if fact["name"] == name], source["fassungVom"]) for name, title in step_titles)
        + '</div><figcaption>Schwellenwerte in Euro nach Stichtag, vom Inkrafttreten des Gesetzes bis zur Fassung vom '
        + e(day(source["fassungVom"])) + '. Jede Achse hat ihren eigenen Maßstab und beginnt nicht bei null: Gezeigt wird, wann sich der Betrag ändert. '
          'Der Schwellenwert für Dienstleistungen gemäß Anhang XVI (Z 2) beträgt unverändert 750\u00a0000 Euro. Die Werte stehen in der Tabelle darunter.</figcaption></figure>')
    audits = demo.get("references", [])
    reference_total = sum(audit["references"] for audit in audits)
    reference_dangling = sum(len(audit["dangling"]) for audit in audits)
    bvergg = next((item for item in norm_sets if item["abbreviation"] == "BVergG 2018"), None)
    bvergg_last = (inventories.get(bvergg["id"], {}).get("checked", {}).get("paragraph", {}).get("maxStem") if bvergg else None) or 382
    bvergg_done = len({section["paragraph"] for section in manifest.get("sections", []) if bvergg and section["sourceId"] == bvergg["id"] and section["paragraph"].isdigit()})
    coverage_figure = ('<figure><div class="panel meters">'
                       + meter("Paragraphen des BVergG 2018 inhaltlich bearbeitet", bvergg_done, int(bvergg_last), "Paragraphen")
                       + meter("Erfasste Aussagen als Regel modelliert", len(modeled), len(statements), "Aussagen")
                       + meter("Fälle sicher entschieden", len(certain), len(cases), "Fällen")
                       + meter("Innere Verweise mit geltendem Ziel", reference_total - reference_dangling, reference_total, "Verweisen")
                       + f'</div><figcaption>Abdeckung mit Nenner. Archiviert und strukturell geprüft sind {len(audits)} Gesetze; inhaltlich modelliert ist ein kleiner Ausschnitt. '
                         'Der Rest der Aussagen ist dokumentiert, aber nicht als Regel gefasst.</figcaption></figure>')
    comparison_rows = [
        ("Website für Laien", "ja, mit Intro und Diagrammen", "nur README und Berichte", "README und Fehler-Explorer", "Web-App"),
        ("Grenzen ausdrücklich genannt", "ja", "ja", "ja", "im Leitfaden für Bots"),
        ("Weg vom Ergebnis zur Quelle", "je Fall und je Aussage", "Quellenakte je Paragraph", "wörtliches Zitat je Befund", "Schlüssel je Stelle"),
        ("Umfang", f"7 Paragraphen inhaltlich, {len(audits)} Gesetze strukturell", "BGB §§ 1–2385 inventarisiert, 631 Normpakete", "3 235 128 Vorschriften", "114 geprüfte Paragraphen"),
        ("Befundverzeichnis", f"{len(demo.get('findings', []))} Einträge mit Grundlage", "eigene Berichte", "65 233 Befunde in fünf Familien", "Befundarten mit Schweregrad"),
        ("Suche, API, Datenformate", "nein; JSON-Bericht", "JSON-Berichte", "CSV, JSON, SQLite, MCP", "API und MCP"),
        ("Unabhängige Gegenprüfung", "zweite Umsetzung, dieselbe Hand", "dokumentiert", "zweites Lesen", "Prüf-Bot"),
    ]
    basis_tag = {"proved": '<span class="tag">bewiesen</span>', "mechanical": '<span class="tag mech">mechanisch</span>',
                 "reading": '<span class="tag read">gelesen</span>'}
    finding_rows = [(item["text"], basis_tag[item["basis"]], item["evidence"]) for item in demo.get("findings", [])]

    fine_total = sum(audit["references"] for audit in demo["fineReferences"])
    fine_dangling = sum(len(audit["dangling"]) for audit in demo["fineReferences"])
    foreign = json.loads((ROOT / "reports/fremdbefunde.json").read_text(encoding="utf-8"))
    calendar = json.loads((ROOT / "reports/kalenderdaten.json").read_text(encoding="utf-8"))

    def foreign_result(item):
        last = item["lastVersionWithTarget"]
        until = ".".join(str(int(part)) for part in reversed(last["until"].split("-"))) if last else ""
        if item["verdict"] == "moved":
            return f"Ziel besteht, hat aber seit der Änderung einen anderen Inhalt; der frühere galt bis {until}"
        if last:
            return f"{', '.join(item['missing'])} fehlt in der geltenden Fassung; zuletzt vorhanden bis {until}"
        return "Ziel fehlt in jeder im RIS geführten Fassung"
    foreign_rows = [(e(f"{item['law']} {item['source']}"), e(item["target"]), e(foreign_result(item)))
                    for item in foreign["results"]]

    lot_sections = []
    for case in lot_cases:
        kind = case["kindText"]
        if case["kind"] == "services" and case["socialServices"]:
            kind += " gemäß Anhang XVI"
        elif case["kind"] != "works":
            kind += " · " + evidence_text[case["annexIII"]]
        facts_line = (f"Gesamt {euro(case['lots'][0]['total'])} Euro · ausgewählt und unter der Losgrenze "
                      f"{euro(case['lots'][0]['selectedTotal'])} Euro · Losgrenze {euro(case['lots'][0]['limit'])} Euro · "
                      f"Auswahl zulässig: {'ja' if case['lots'][0]['selectionAdmissible'] else 'nein'} · "
                      f"Schwellenwert {' / '.join(candidate['text'] for candidate in case['candidates'])}")
        rows = [(euro(lot["value"]) + " Euro", "ja" if lot["selected"] else "nein",
                 badge(lot["finding"]) + reasons(lot["finding"])) for lot in case["lots"]]
        lot_sections.append(
            f'<div class="panel"><h3><code>{e(case["id"])}</code> · {e(kind)}</h3>'
            f'<p>{e(case["description"])}</p><p class="reason">Stichtag {e(day(case["on"]))} · {e(facts_line)}</p>'
            + table(["Los", "ausgewählt", "Bereich"], rows, numeric=(0,)) + "</div>")

    estimation_rows = [(f'<code>{e(item["id"])}</code>', e(item["description"]),
                        euro(item["value"]) + " Euro") for item in demo["estimations"]]

    proof = {"yes": "ja", "no": "nein", "unknown": "ungeklärt", "disputed": "strittig"}
    leases = demo["leaseCases"]
    lease_open = sum(case["finding"]["status"] == "open" for case in leases)
    lease_badge = {"expires": "unter", "indefinite": "ober", None: "open"}
    lease_rows = [(f'<code>{e(case["id"])}</code>', e(case["description"]), e(day(case["agreedOn"])), e(str(case["months"])),
                   e(proof[case["entrepreneur"]]),
                   f'<span class="badge {lease_badge[case["finding"]["effect"]]}">{e(case["finding"]["text"])}</span>'
                   + "".join(f'<div class="reason">{e(reason)}</div>' for reason in case["finding"]["reasons"]))
                  for case in leases]

    certificates = demo["certificateCases"]
    certificate_open = sum(case["finding"]["status"] == "open" for case in certificates)
    certificate_badge = {True: "unter", False: "ober", None: "open"}
    certificate_rows = [(f'<code>{e(case["id"])}</code>', e(case["description"]),
                         e(day(case["issued"])) if case["issued"] else "–", e(day(case["decisiveDay"])),
                         f'<span class="badge {certificate_badge[case["finding"]["fits"]]}">{e(case["finding"]["text"])}</span>'
                         + "".join(f'<div class="reason">{e(reason)}</div>' for reason in case["finding"]["reasons"]))
                        for case in certificates]

    signatures = demo["signatureCases"]
    signature_open = sum(case["finding"]["status"] == "open" for case in signatures)
    signature_badge = {"satisfied": "unter", "repairable": "open", "excluded": "ober", None: "open"}
    signature_rows = [(f'<code>{e(case["id"])}</code>', e(case["documentText"]), e(case["description"]),
                       f'<span class="badge {signature_badge[case["finding"]["outcome"]]}">{e(case["finding"]["text"])}</span>'
                       + "".join(f'<div class="reason">{e(reason)}</div>' for reason in case["finding"]["reasons"]))
                      for case in signatures]

    deadlines = demo["deadlineCases"]
    deadline_open = sum(case["finding"]["status"] == "open" for case in deadlines)
    deadline_decided = [case for case in deadlines if case["decided"]]
    deadline_badge = {True: "unter", False: "ober", None: "open"}
    deadline_rows = [(f'<code>{e(case["id"])}</code>', e(case["description"])
                      + (f'<div class="reason">{e(case["decided"]["source"])}</div>' if case["decided"] else ""),
                      e(" oder ".join(day(last) for last in case["lastDays"]) or "–"),
                      f'<span class="badge {deadline_badge[case["finding"]["answer"]]}">{e(case["finding"]["text"])}</span>'
                      + "".join(f'<div class="reason">{e(reason)}</div>' for reason in case["finding"]["reasons"]))
                     for case in deadlines]

    suitability = demo["suitabilityCases"]
    suitability_open = sum(case["finding"]["status"] == "open" for case in suitability)
    # Ein Ja ist je nach Frage günstig (erreicht) oder ungünstig (auszuschließen).
    favourable = {"evidence": True, "minor": True, "review": False, "minimum": True, "product": True, "insurance": True, "liability": True, "demandedSum": True, "sumBinding": True,
                  "turnover": True, "capacity": True, "references": True, "municipal": False,
                  "offered": True, "sheet": True, "equivalence": True, "late": True, "language": True, "revision": True, "route": True, "lastCall": False,
                  "signing": True, "clarify": False, "powerTime": True,
                  "arrears": False, "database": False, "person": False}
    suitability_groups = {}
    for case in suitability:
        answer = case["finding"]["answer"]
        shade = "open" if answer is None else "unter" if answer == favourable[case["question"]] else "ober"
        suitability_groups.setdefault(case["questionText"], []).append(
            (f'<code>{e(case["id"])}</code>', e(case["description"]),
             f'<span class="badge {shade}">{e(case["finding"]["text"])}</span>'
             + "".join(f'<div class="reason">{e(reason)}</div>' for reason in case["finding"]["reasons"])))
    suitability_tables = "".join(f"<h3>{e(text)}</h3>" + table(["Fall", "Sachverhalt", "Ergebnis"], rows)
                                 for text, rows in suitability_groups.items())

    source_rows = []
    for item in norm_sets:
        inventory = inventories.get(item["id"], {})
        lapsed = inventory.get("checked", {}).get("lapsed", {}).get("records")
        last = inventory.get("checked", {}).get("paragraph", {}).get("maxStem")
        inventory_link = (f'<a href="{REPO}/reports/inventar-{file_slug(item["abbreviation"])}.md">'
                          f'Inventar</a>') if inventory else "–"
        organ = item.get("stammfassung") or item.get("kundmachungsorgan") or ""
        law = item["law"] if item.get("lawType") in ("BG", "LG") else organ + " (" + item["law"][:60] + "…)"
        source_rows.append((
            e(item["abbreviation"]), e(item.get("lawTypeText") or "–"), e(law), f'<code>{e(item["gesetzesnummer"])}</code>',
            f'{item["fassungDocuments"]:,}'.replace(",", "\u00a0") + " / " + f'{item["documents"]:,}'.replace(",", "\u00a0"),
            e(day(item["fassungVom"])), e(f"bis § {last}" if last else "–"),
            e(str(lapsed) if lapsed is not None else "–"), inventory_link,
        ))

    css = CSS
    rechner = json.loads((ROOT / "reports/rechner.json").read_text(encoding="utf-8"))
    rechner["quellen"] = calculator_sources(manifest, set(CALCULATOR_RULE) | {
        identity for period in rechner["periods"] for situation in period["situations"]
        for candidate in situation["candidates"] for identity in candidate["sources"]})
    rechner["regel"] = CALCULATOR_RULE
    mietrechner = json.loads((ROOT / "reports/mietrechner.json").read_text(encoding="utf-8"))
    mietrechner["quellen"] = calculator_sources(
        manifest, {identity for period in mietrechner["periods"] for identity in period["sources"]})
    faults = [item for item in demo["findings"] if item["claim"] == "fault"]
    finding_table = table(["Befund", "Grundlage", "Woher"], [(e(text), tag, e(basis)) for text, tag, basis in finding_rows])
    index_body = f"""
<div class="auftakt">
<h1>Österreichisches Recht zum Nachrechnen</h1>
<p>Zwei Rechner, zum Vergaberecht und zum Mietrecht. Jedes Ergebnis nennt den Wortlaut im RIS, auf dem es beruht. Reichen die Angaben nicht, bleibt es offen.</p>
</div>
<section class="rechner-abschnitt">
<h2 id="rechner">Ober- oder Unterschwellenbereich?</h2>
<p>Ab einem bestimmten Auftragswert gelten im Vergaberecht die strengeren, EU‑weiten Regeln.</p>
{calculator_form(rechner)}
</section>

<section class="rechner-abschnitt">
<h2 id="mietrechner">Ist die Befristung des Mietvertrags wirksam?</h2>
<p>Wohnungen dürfen nur schriftlich und nicht beliebig kurz befristet werden. Für Befristungen ab 1.1.2026 sind es mindestens fünf Jahre, wenn der Vermieter Unternehmer ist, sonst drei.
Ist die Befristung zu kurz oder nur mündlich, gilt der Vertrag als unbefristet.</p>
{lease_calculator_form(mietrechner)}
</section>

<section class="abschnitt">
<h2 id="befunde">Was wir im Gesetz gefunden haben</h2>
<div>
<p>Wir haben die inneren Verweise in {len(audits)} Gesetzen geprüft, vom Vergaberecht über das ABGB bis zu Mietrecht und dem Baurecht aller neun Länder: Gibt es die genannte Stelle noch? {len(faults)} Befunde halten wir für mutmaßliche Fehler. Drei Beispiele:</p>
<dl class="paare">
<div><dt>BVergGVS 2012 § 112 Abs. 4</dt><dd>spricht von Rahmenvereinbarungen „gemäß § 30 Abs. 3 oder 4 Z 1“. § 30 Abs. 4 hat keine Z 1. Vermutlich ist § 130 gemeint, der genau das regelt.</dd></div>
<div><dt>BVergG 2018 § 151 Abs. 8</dt><dd>erklärt § 64 Abs. 6 für anwendbar. Diesen Absatz hat die Novelle 2026 mit 1. Oktober aufgehoben.</dd></div>
<div><dt>ABGB § 870</dt><dd>verweist auf § 55, der seit 1938 außer Kraft ist.</dd></div>
</dl>
{fold(f"Alle {len(finding_rows)} Befunde mit Grundlage", finding_table)}
<p class="reason">Ob eine Stelle wirklich ein Fehler ist, entscheidet die fachjuristische Prüfung; die steht noch aus. Die Verweise auf § 44 Abs. 2 Z 2 BVergG 2018 hatte
<a href="https://github.com/haraldschilly/austrian-law-lean">austrian-law-lean</a> schon vor uns verzeichnet; dort sind über 600 Gesetze auf solche Verweise durchsucht.
Wie wir prüfen: <a href="#querverweise">Querverweise</a>.</p>
</div>
</section>

<section class="abschnitt">
<h2 id="beweis">Was heißt hier „bewiesen“?</h2>
<div>
<p>Die Regeln stehen in <a href="https://lean-lang.org/">Lean 4</a>, einer Sprache mit eingebautem Beweisprüfer. Bei jedem Ergebnis steht, worauf es beruht:</p>
<dl class="paare">
<div><dt><span class="tag">bewiesen</span></dt><dd>Gilt für jede mögliche Eingabe, geprüft vom Lean-Kernel. Beispiel: Sagt das Modell „Oberschwellenbereich“, stimmt das für jeden in Betracht kommenden Schwellenwert und jeden Wert in der angegebenen Spanne.</dd></div>
<div><dt><span class="tag mech">mechanisch</span></dt><dd>Von einem Skript nachgerechnet. Beispiel: Jedes Zitat steht wörtlich an der genannten Stelle im RIS.</dd></div>
<div><dt><span class="tag read">gelesen</span></dt><dd>Eine Auslegung durch Menschen oder KI. Beispiel: was als „Los“ zählt. Hier können wir irren.</dd></div>
</dl>
<p class="reason">Der Beweis zeigt, dass das Modell richtig rechnet. Er zeigt nicht, dass wir das Gesetz richtig gelesen haben. Alle Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a>.</p>
</div>
</section>

<section class="abschnitt">
<h2 id="daten">Weiterverwenden</h2>
<div>
{table(["Was", "Format", "Wofür"], [
 ("Vergaberecht im Wortlaut: alle Fassungen mit Geltungszeitraum", '<a href="../../reports/gesetze/index.json">JSON, Markdown</a>', "Nachschlagen und Suche in eigenen Programmen; Quelle RIS, CC BY 4.0"),
 ("Schwellenwerte je Zeitraum und Auftragslage", '<a href="../../reports/rechner.json">JSON</a>', "eigene Werkzeuge; jeder Betrag mit Kennung seiner Quelle"),
 ("Mindestbefristung nach § 29 MRG je Zeitraum", '<a href="../../reports/mietrechner.json">JSON</a>', "eigene Werkzeuge; mit Kennung der Quellen"),
 ("Datum von Eignungsnachweisen: Regeln, offene Lesarten, Fälle", '<a href="../../reports/nachweisregeln.json">JSON</a>', "Prüfprogramme für Angebote; jede Regel mit Kennung der Quelle"),
 ("Signatur und Unterschrift: gesetzliche Form je Unterlage, Fälle", '<a href="../../reports/signaturregeln.json">JSON</a>', "Prüfprogramme für Angebote; jede Regel mit Kennung der Quelle"),
 ("Stillhaltefrist, Zuschlag und Antragsfristen: Regeln, offene Lesarten, Fälle", '<a href="../../reports/fristregeln.json">JSON</a>', "Fristen berechnen und prüfen; jede Regel mit Kennung der Quelle"),
 ("Streitfragen der Eignungsprüfung: Personenkreis, offene Lesarten, Fälle", '<a href="../../reports/eignungsregeln.json">JSON</a>', "Prüfprogramme für Angebote; jede Regel mit Kennung der Quelle"),
 (f"{len(cases)} Fälle und {len(lots)} Lose mit Ergebnis", '<a href="../../reports/demo.json">JSON</a>', "Vergleich mit eigenen Ergebnissen, auch von KI-Systemen"),
 (f"{len(finding_rows)} Befunde", '<a href="../../results/faults.csv">CSV</a>, <a href="../../results/faults.jsonl">JSONL</a>', "gemeinsames Format von awesome-formal-law"),
 ("Regeln und Beweise", '<a href="https://github.com/devskale/lean4austrianlaw">Lean 4 auf GitHub</a>', "prüfen, übernehmen, erweitern"),
])}
<p class="reason">Code unter Apache-2.0; einzelne Teile stammen aus einem Projekt ohne Lizenz und sind davon ausgenommen (<a href="https://github.com/devskale/lean4austrianlaw/blob/main/NOTICE">NOTICE</a>). Rechtstexte aus dem RIS (CC BY 4.0).</p>
</div>
</section>

<section class="abschnitt">
<h2 id="umfang">Was das Projekt kann und was nicht</h2>
<div>
<ul>
<li>Inhaltlich bearbeitet sind {bvergg_done} von {bvergg_last} Paragraphen des BVergG 2018: die Schwellenwerte, der geschätzte Auftragswert und die Lose (§§ 12 bis 16). Auf Verweise geprüft sind {len(audits)} Gesetze.</li>
<li>Mietrecht (MRG) und Baurecht (zehn Gesetze der neun Länder) sind archiviert und auf ihre Struktur geprüft. Codiert ist daraus eine Regel: die <a href="belege.html#befristung">Mindestbefristung von Mietverträgen</a> (§ 29 MRG).</li>
<li>Nicht erfasst sind Sektorenauftraggeber, Konzessionen, Aufträge im Verteidigungsbereich, Wettbewerbe und die Wahl des Vergabeverfahrens.</li>
<li>Die juristische Durchsicht der Lesarten durch eine zweite Person steht aus. Wer das tun möchte: Der <a href="review-bogen.html">Review-Bogen</a> liegt bereit, Rückmeldungen gern als <a href="https://github.com/devskale/lean4austrianlaw/issues">Issue</a>.</li>
</ul>
<p>Alle Fälle, Nachweise, Quellen und Grenzen im Einzelnen: <a href="belege.html">Belege und Einzelheiten</a>. Ohne Vorwissen: das <a href="intro.html">Intro</a>.</p>
</div>
</section>
"""
    evidence_body = f"""
<h1>Belege und Einzelheiten</h1>
<h2 id="stand">Stand</h2>
<div class="kennzahlen">
{card(len(cases), "Fälle, davon " + str(len(open_cases)) + " offen")}
{card(f"{len(lot_cases)} / {len(lots)}", "Losfälle / Lose, davon " + str(len(lot_open)) + " offen")}
{card(f"{len(modeled)} / {len(statements)}", "modellierte / erfasste Aussagen")}
{card(f"{len(theorems)} / {audited}", "Nachweise im Regelkatalog / im Axiomaudit")}
{card(len(norm_sets), "archivierte Vorschriften aus dem RIS")}
</div>
<p class="reason">Normenstand <code>{e(source["sourceId"])}</code>, Sammelhash <code>{e(source["fassungAggregateSha256"][:16])}…</code>.
Jede Zahl auf dieser Seite stammt aus <a href="../../reports/demo.json">reports/demo.json</a>; die Rechtsfolgen sind von Lean bewiesen.</p>

{outcome_figure}
{coverage_figure}

<h2 id="methodik-kurz">Methodik in drei Sätzen</h2>
{chain_figure()}
<p>Bewiesen wird, was das Modell unter einer offen daliegenden Lesart folgt; nicht bewiesen wird die Lesart.
Fünf Ebenen prüfen das Archiv, das Inventar, die Aussagen, das Modell und die Querverweise, jede mit eigener Maschine und eigener Grenze.
Der Korpus folgt Regeln: die drei Vergabegesetze als Paket, das ABGB als Grundlage und Maßstab, Miet- und Baurecht als nächste Gebiete, weitere Vorschriften nur, wenn eine Frage sie verlangt.
Kurz und ohne Vorwissen: das <a href="intro.html">Intro</a>. Alles dazu in der <a href="methodik.html">Methodik</a>: Vertrauenskette, Korpusregeln und das, was ein schwächeres Modell übernehmen darf.</p>

<h2 id="schwellenwerte">Schwellenwerte nach Stichtag</h2>
<p>Der Gesetzestext von 2018 nennt 144 000, 221 000 und 5 548 000 Euro. Die Fußnoten zu § 12 Abs. 1 führen die geänderten Beträge mit Stichtag an.
Welcher Betrag gilt, hängt daher vom Stichtag ab: Am Stichtag einer Kundmachung gilt bereits der neue Betrag, am Tag davor noch der alte.</p>
{step_figure}
{fold(f"Alle {len(threshold_rows)} Einträge mit Betrag, Stichtag und Quellen", table(["Auftragsart", "ab", "Betrag", "Quelle im Manifest"], threshold_rows, numeric=(1, 2)))}
<p class="reason">Jeder Eintrag beruht auf drei Quellen: der Fußnote in § 12, dem Betrag in der Kundmachung und ihrem Anwendungstag („ab 1. Jänner … anzuwenden“).
Die Fußnoten 2 und 3 nennen ihre Kundmachungsorgane nicht; die fünf Schwellenwert-Kundmachungen (BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026, 215/2026) sind seit dem 10.12.2026 selbst archiviert.
Ihr Inkrafttreten im RIS (30.11.2019, 18.12.2021, 14.12.2023, 21.7.2026) ist der Tag der Kundmachung; die Anwendung beginnt nach ihrem Wortlaut jeweils am 1. Jänner.</p>

<h2 id="faelle">Fälle</h2>
<p>Ein Fall nennt Auftragsart, Auftraggeberkategorie mit Beleglage, Stichtag und geschätzten Auftragswert. Das Ergebnis ist nur sicher, wenn es für
jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls gleich lautet; sonst bleibt es offen, und die Lücken werden benannt.</p>
{case_rows_html}
<p class="reason">Z 1 und Z 3 bezeichnen Liefer- und Dienstleistungsaufträge nach der Auftraggeberkategorie, S Dienstleistungen nach Anhang XVI.
„?“ kennzeichnet eine ungeklärte, „!“ eine strittige Auftraggeberkategorie.</p>

<h2 id="lose">Lose</h2>
<p>Erreicht der kumulierte Wert aller Lose den Schwellenwert, gelten alle Lose als im Oberschwellenbereich, außer den vom Auftraggeber ausgewählten
Losen unter der Losgrenze (Bauaufträge 1 000 000 Euro, sonst 80 000 Euro), sofern ihr Wert 20 % des Gesamtwerts nicht übersteigt.</p>
<div class="lotgrid">{''.join(lot_sections)}</div>

<h2 id="nachweisalter">Vergaberecht: Wie alt darf ein Nachweis sein?</h2>
<p>Für Nachweise, die Bieter vorlegen (Strafregister, Firmenbuch, Kontobestätigung, Rückstandsbescheinigung), nennt das BVergG 2018 kein Höchstalter; es kommt aus der Ausschreibung.
Sechs Monate gelten nur für Auskünfte aus den Verwaltungsstrafevidenzen, die der Auftraggeber selbst einholt (§ 81 Abs. 2, § 82 Abs. 3), und nicht bei Direktvergaben.
Maßgeblich ist der Tag, an dem die Eignung vorliegen muss, im offenen Verfahren die Angebotsöffnung. Seit 1.3.2026 kann er für Zuverlässigkeit und Leistungsfähigkeit später liegen (§ 79 Abs. 2), für die Befugnis nicht.</p>
<p>{len(certificates)} Fälle, davon {certificate_open} offen. Offen bleibt ein Fall, wenn vier vertretbare Lesarten oder ungeklärte Tatsachen zu verschiedenen Ergebnissen führen.</p>
{table(["Fall", "Sachverhalt", "ausgestellt", "maßgeblicher Tag", "Ergebnis"], certificate_rows, numeric=(2, 3))}
<p class="reason">{e(demo["certificateScope"])} Keine Rechtsberatung. Die Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a> (L17 bis L20); Regeln und Fälle maschinenlesbar in {link("reports/nachweisregeln.json")}.</p>

<h2 id="signatur">Vergaberecht: Was muss signiert sein?</h2>
{table(["Unterlage", "elektronisch", "auf Papier"], [
 ("Angebot", "qualifizierte Signatur, qualifiziertes Siegel, Amtssignatur oder gleichwertig gesicherte Übermittlung (§ 48 Abs. 12)", "Datum und rechtsgültige Unterschrift (§ 127 Abs. 1 Z 9)"),
 ("Teilnahmeantrag, Wettbewerbsarbeit, Ausschreibungsunterlagen, Auftragsbestätigung", "wie beim Angebot; nicht bei Wettbewerben im Unterschwellenbereich (§ 165 Abs. 8)", "im Gesetz nicht verlangt"),
 ("Korrektur eines Papierangebots", "–", "Datum und rechtsgültige Unterschrift (§ 126 Abs. 6)"),
 ("Eignungsnachweise und andere Beilagen", "im Gesetz nicht verlangt, nur wenn die Ausschreibung es vorsieht", "im Gesetz nicht verlangt, nur wenn die Ausschreibung es vorsieht"),
])}
<p>Bei Direktvergaben gelten diese Formvorschriften nicht. Unterschreiben muss, wer das Unternehmen zivilrechtlich binden kann; im Firmenbuch eingetragen sein muss die Person dafür nicht.
Offen ist, ob eine fehlende Signatur nachgeholt werden kann, wenn das Angebot den Bieter ohnehin bindet. Beide Lesarten sind codiert.</p>
<p>{len(signatures)} Fälle, davon {signature_open} offen.</p>
{table(["Fall", "Unterlage", "Sachverhalt", "Ergebnis"], signature_rows)}
<p class="reason">{e(demo["signatureScope"])} Keine Rechtsberatung. Die Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a> (L21, L22); Regeln und Fälle maschinenlesbar in {link("reports/signaturregeln.json")}.</p>

<h2 id="fristen">Vergaberecht: Stillhaltefrist, Zuschlag und Antragsfristen</h2>
{table(["Vorgang", "Frist", "verlängert sich über"], [
 ("Zuschlag nach der Mitteilung der Zuschlagsentscheidung (§ 144)", "erst nach 10 Tagen, bei Versand per Post nach 15", "Samstag, Sonntag, Feiertag; strittig: Karfreitag und 24. Dezember"),
 ("Nachprüfungsantrag (§ 343 Abs. 1 und 2)", "10 Tage, bei Versand per Post 15; bei Direktvergaben 10 Tage ab möglicher Kenntnis", "Samstag, Sonntag, Feiertag, Karfreitag, 24. Dezember"),
 ("Antrag gegen die Ausschreibung (§ 343 Abs. 3)", "bei einer Angebotsfrist über 17 Tagen bis 7 Tage vor deren Ende", "strittig, auch wie zurückzurechnen ist"),
 ("Feststellungsantrag (§ 354 Abs. 2)", "6 Monate ab möglicher Kenntnis vom Zuschlag", "Samstag, Sonntag, Feiertag, Karfreitag, 24. Dezember"),
])}
<p>Der Tag der Mitteilung zählt nicht mit. Ein Zuschlag vor Ablauf der Stillhaltefrist ist nichtig. Bei Abrufen aus Rahmenvereinbarungen und bei nur einem Bieter läuft keine Stillhaltefrist.</p>
<p>Fällt der letzte Tag auf den Karfreitag oder den 24. Dezember, kann die Stillhaltefrist vor der Antragsfrist enden. Wer sicher gehen will, wartet mit dem Zuschlag auch das Ende der Antragsfrist ab.</p>
<p>{len(deadlines)} Fälle, davon {deadline_open} offen. {len(deadline_decided)} stammen aus Entscheidungen des Bundesverwaltungsgerichts; in allen stimmt das Ergebnis überein, auch der letzte Tag, wo das Gericht ihn nennt.</p>
{table(["Fall", "Sachverhalt", "letzter Tag", "Ergebnis"], deadline_rows)}
<p class="reason">{e(demo["deadlineScope"])} Keine Rechtsberatung. Die Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a> (L40 bis L42); Regeln und Fälle maschinenlesbar in {link("reports/fristregeln.json")}.</p>

<h2 id="streitfragen">Vergaberecht: strittige Punkte der Eignungsprüfung</h2>
<p>{len(suitability)} Fälle zu Fragen, bei denen Prüfer in der Praxis verschieden entscheiden; {suitability_open} bleiben offen. Die Beispiele sind bis auf eines erfunden.</p>
<ul>
<li>In Verfahren, die vor dem 1.3.2026 eingeleitet wurden, ist ein erst nach der Angebotsöffnung ausgestellter Nachweis nie sicher verwendbar. Eine spätere Signatur ändert daran nichts.</li>
<li>Auch Prokuristen brauchen einen Strafregisterauszug, außer die Ausschreibung nimmt sie aus.</li>
<li>Für „geringfügig“ gibt es keine feste Grenze in Euro. Nach allen drei Maßstäben, die wir gefunden haben, ist ein neuer Rückstand bis 5 % eines Monatsbeitrags geringfügig;
mehr als etwa ein voller Monatsbeitrag ist es nicht, sofern er über 100 Euro liegt. Dazwischen entscheidet der Einzelfall.</li>
<li>Der Prüfer entscheidet darüber nicht frei: Er muss sein Urteil begründen, die gesetzliche Folge ziehen und gleiche Fälle gleich behandeln.</li>
<li>Eine Haftpflichtversicherung muss am maßgeblichen Tag bestehen, die Tätigkeit decken und die verlangte Summe erreichen. Am sichersten ist eine Bestätigung des Versicherers mit genau diesen Angaben.</li>
<li>Wie hoch die Versicherungssumme sein darf, richtet sich nach dem denkbaren Schaden, nicht nach dem Auftragswert. Eine überzogene Summe gilt trotzdem, wenn niemand die Ausschreibung rechtzeitig anficht.</li>
<li>Ein verlangter Mindestumsatz darf höchstens das Zweifache des Auftragswerts betragen, außer bei begründeten besonderen Risiken.</li>
<li>Referenzen zählen bei Bauaufträgen fünf Jahre, sonst drei. Fremde Referenzen zählen nur, wenn das andere Unternehmen die Leistung auch ausführt.</li>
<li>Eine Bestätigung über die Kommunalsteuer verlangt das Gesetz nicht. Verlangt sie die Ausschreibung für alle Standorte, braucht es eine je Gemeinde, in der Kommunalsteuer anfällt; Baustellen zählen erst ab mehr als sechs Monaten.</li>
<li>Ein Produkt muss im Angebot eindeutig bezeichnet sein. Nur der Hersteller oder „oder gleichwertig“ genügt nicht. Bleibt das Feld leer, gilt ein in der Ausschreibung genanntes Beispiel als angeboten.</li>
<li>Ein Datenblatt muss zur angebotenen Ausführung gehören und jeden verlangten Wert zeigen. Ein eindeutig verfehlter Wert lässt sich nicht durch ein neues Blatt beheben, eine fehlende Angabe ist zu klären.</li>
<li>Eigenerklärung, Datenbank und früheres Verfahren sind keine eigene Anforderung, sondern andere Wege zum selben Nachweis. Nach einer bloßen Eigenerklärung ist die erste Aufforderung noch keine Mängelbehebung; wer den Nachweis schon führt oder auf eine Datenbank verweist, bekommt nur eine.</li>
<li>Vertreten zwei Personen nur gemeinsam, genügt die Unterschrift einer allein nicht. Hatte sie bis zum Ende der Angebotsfrist eine Vollmacht, ist das Angebot gültig, auch wenn die Vollmacht nicht beilag. Fehlt sie in den Unterlagen, muss der Auftraggeber zuerst nachfragen.</li>
<li>Einen Auszug aus der Insolvenzdatei muss eine Gesellschaft nicht vorlegen; der Auftraggeber sieht selbst nach.</li>
<li>Datenblätter und Zertifikate haben im Vergaberecht kein Höchstalter. Sie müssen zutreffen und gültig sein.</li>
</ul>
{suitability_tables}
<p class="reason">{e(demo["suitabilityScope"])} Keine Rechtsberatung. Die Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a> (L19, L23 bis L39); Regeln und Fälle maschinenlesbar in {link("reports/eignungsregeln.json")}.</p>

<h2 id="befristung">Mietrecht: Mindestbefristung</h2>
<p>Endet ein befristeter Mietvertrag mit Ablauf der Zeit, oder gilt er als unbefristet? Bei Wohnungen verlangt § 29 MRG Schriftform und mindestens drei Jahre.
Für Befristungen, die seit 1.1.2026 vereinbart werden, sind es fünf Jahre, wenn der Vermieter Unternehmer ist. {len(leases)} Fälle, davon {lease_open} offen.</p>
{table(["Fall", "Sachverhalt", "vereinbart am", "Monate", "Vermieter Unternehmer", "Ergebnis"], lease_rows, numeric=(2, 3))}
<p class="reason">Bewiesen ist unter anderem: Ob der Vermieter Unternehmer ist, entscheidet genau dann, wenn eine Wohnung nach dem 31.12.2025 schriftlich auf mindestens drei und weniger als fünf Jahre vermietet wird.
{e(demo["leaseScope"])} Keine Rechtsberatung. Die Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a> (L14 bis L16).</p>

<h2 id="fremde-befunde">Fremde Befunde nachgerechnet</h2>
<p>Das Projekt <a href="https://github.com/haraldschilly/austrian-law-lean">austrian-law-lean</a> führt eine Liste mutmaßlicher Fehler in österreichischen Gesetzen.
{len(foreign["results"])} Verweisstellen daraus haben wir an einem eigenen RIS-Abruf (Fassung vom {e(foreign["fassungVom"])}) geprüft: {sum(r["confirmed"] for r in foreign["results"])} bestätigt. Grundlage ist ein Skript, kein Lean-Beweis.</p>
{table(["Stelle", "Verweist auf", "Ergebnis"], foreign_rows)}
<p class="reason">Einzelheiten im <a href="../../reports/fremdbefunde.json">Bericht</a>. Die fünf fehlenden Ziele findet auch unsere eigene <a href="#querverweise">Prüfung auf Absatz- und Ziffernebene</a>, ohne die Stellen zu kennen. Gefunden hat die Stellen das andere Projekt. Geprüft ist die geltende Fassung; bei EPG § 19 und TEG ist nach dem dort angeführten Übergangsrecht auf ältere Fälle die frühere Fassung anzuwenden, in der es das Ziel gibt. Das Übergangsrecht haben wir nicht nachgeprüft.</p>

<h2 id="grenzen">Grenzen</h2>
<p>{e(demo["scope"])}</p>
<div class="note">Der Beweis zeigt, dass das Modell richtig rechnet. Er zeigt nicht, dass das Gesetz richtig gelesen ist, und nicht, dass die Tatsachen eines Falls stimmen.
Die fachjuristische Prüfung bleibt eigene Aufgabe; alle Lesarten stehen dafür im <a href="review-bogen.html">Review-Bogen</a>.</div>
<ul>
<li>Vorausgesetzt ist ein öffentlicher Auftraggeber nach dem 2. Teil des BVergG 2018. Für Sektorenauftraggeber (§ 185), Konzessionen und Aufträge nach dem BVergGVS 2012 gelten andere Schwellenwerte; sie sind nicht modelliert.</li>
<li>Ungeklärt oder strittig können die Auftraggeberkategorie, die Einstufung nach Anhang XVI und der Wert (als Intervall) sein. Auftragsart, Stichtag, Loswerte und Losauswahl gehen als feste Angaben ein.</li>
<li>Der Schwellenwert richtet sich nach dem Zeitpunkt der Schätzung (§ 13 Abs. 3), und die Beträge einer Kundmachung gelten ab ihrem Anwendungstag, nicht ab der Kundmachung. Beides ist Lesart.</li>
<li>Ein Stichtag, den es im Kalender nicht gibt oder der vor dem 21.8.2018 liegt, und ein Intervall mit vertauschten Grenzen werden nicht ausgewertet; das Ergebnis bleibt offen.</li>
<li>Wettbewerbe (§ 12 Abs. 2 und 3) und die Einschränkung für das Bundesministerium für Landesverteidigung sind nicht modelliert.</li>
<li>Die Wahl des Vergabeverfahrens und das Übergangsrecht der Novellen sind nicht Teil des Modells.</li>
<li>Die Schwellenwerte stammen aus den Fußnoten der konsolidierten RIS-Fassung.</li>
<li>Bei den Losen zählt ein ausgewähltes Los ab der Losgrenze nicht zur 20-%-Grenze; das ist eine ausgewiesene Lesart des Texts. Die strengere Lesart ist ebenfalls codiert, und ein Satz zeigt den Grenzfall, an dem beide abweichen.</li>
</ul>
<p class="reason">Mehr in {link("docs/modell.md")}; wie wir Lean einsetzen, verglichen mit lean4germanlaw, Lexifina und offenesrecht.at: {link("docs/lean-nachweise.md", "docs/lean-nachweise.md")}.</p>

<h2 id="vergleich">Vergleich mit anderen Projekten</h2>
<p>Drei Projekte arbeiten mit denselben Grundregeln: nur Lean-Kern, keine eigenen Axiome, Bewiesenes und Gelesenes getrennt.
Bei Ehrlichkeit und Nachvollziehbarkeit sind wir gleichauf oder besser, bei Umfang und Werkzeugen klar dahinter.</p>
{table(["", "Dieses Projekt", "lean4germanlaw", "Lexifina lean-us-law", "offenesrecht.at"], [(e(a), e(b), e(c), e(d), e(f)) for a, b, c, d, f in comparison_rows])}
<p class="reason">Stand 11.12.2026, Angaben zu diesem Projekt laufend. Den Fehler-Explorer von Lexifina und große Teile der Startseite von offenesrecht.at konnten wir nicht abrufen; die Angaben dazu stammen aus README und API-Beschreibung.
Übernommen haben wir Abdeckung mit Nenner und Befunde mit Grundlage. Mehr in {link("docs/lean-nachweise.md")} und {link("NOTES.md")}.</p>

<h2 id="ausblick">Ausblick</h2>
<p>Zuerst kommt, was die Aussagekraft des Vorhandenen erhöht, dann der Ausbau. Die Reihenfolge folgt dem Abgleich mit der etablierten Praxis und dem Vergleich oben.</p>
<div class="spalten">
<div><h3>Als Nächstes</h3><ul>
<li>Auftragsart als ungeklärte Tatsache; Sektorenauftraggeber und Konzessionen</li>
<li>Testfragen für KI-Systeme aus den Fällen; englische Kurzfassung</li>
</ul></div>
<div><h3>Danach</h3><ul>
<li>Gerüstwerkzeug, Satzkatalog und Arbeitsanleitung für weitere Paragraphen</li>
<li>Verhältnis der Novelle BGBl. I Nr. 8/2026 zur Vergabeverordnung klären</li>
</ul></div>
<div><h3>Größer</h3><ul>
<li>Juristische Durchsicht der Lesarten durch eine zweite Person; der <a href="review-bogen.html">Review-Bogen</a> liegt vor</li>
<li>Ausschlussgründe, Fristen, Zuschlag, Nachprüfungsverfahren</li>
<li>Rechtsprechung aus dem RIS als Anschlussquelle</li>
</ul></div>
</div>
<p class="reason">Vollständig in {link("STATUS.md", "Arbeitsstand und Ausblick")}.</p>


<h2 id="pruefung">Was geprüft ist</h2>
{table(["Gegenstand", "Stand"], [
 ("Quellen", f"{len(laws)} Gesetze und {len(notices) + len(ordinances)} weitere Vorschriften aus dem RIS (Bundes- und Landesrecht konsolidiert, OGD-RIS API), Fassung vom {e(source['fassungVom'])} und Fassungsverlauf; jede Datei per SHA-256 gebunden, offline geprüft."),
 ("Inventare", "Alle Gesetze in Lean geprüft: eindeutige Schlüssel, aufsteigende und lückenlose Paragraphennummern, Status."),
 ("Aussagen", f"{len(statements)} Aussagen in §§ {', '.join(paragraphs[:-1])} und {paragraphs[-1] if len(paragraphs) > 1 else paragraphs[0]} BVergG 2018 und seinen Anhängen X und XI, in den Schwellenwert-Kundmachungen und in §§ 29 und 49k MRG mit Fundstelle und Quellausschnitt; {len(modeled)} an Regeln gebunden, {len(statements) - len(modeled)} nur dokumentiert."),
 ("Schwellenwerte", f"§ 12 Abs. 1 mit den Fußnoten Anm. 1 bis 3: {checked_facts} Einträge, jeder Betrag im Wortlaut nachgewiesen; Stichtagsabhängigkeit bewiesen. Lean liest Stichtag und Betrag selbst aus dem Wortlaut der Fußnoten und der Kundmachungen; ein Satz zeigt, dass die Tabelle dem Gelesenen gleicht."),
 ("Gegenprobe", f"Zweite Schwellenwert-Funktion in Lean, für jeden gültigen Tag gleich der ersten (bewiesen). Ein Python-Skript liest die Beträge aus dem Quellenmanifest und rechnet {len(demo['thresholds'])} Tabellenzeilen, {len(cases)} Fälle, {len(lots)} Lose, {len(leases)} Mietfälle, {len(certificates)} Nachweisfälle, {len(signatures)} Signaturfälle, {len(deadlines)} Fristfälle und {len(suitability)} Eignungsfälle unabhängig von Lean nach; alle Ergebnisse stimmen überein. Beide Fassungen stammen von derselben Hand."),
 ("Bereich", "§ 12 Abs. 1 und 3: Ober- und Unterschwellenbereich, erschöpfend und gegenseitig ausschließend, Grenzfälle „mindestens“ und „nicht erreicht“."),
 ("Schätzung", "§ 13 Abs. 1 und 3, § 15 Abs. 1, § 16 Abs. 2: Wert ohne Umsatzsteuer, Stichtag der Schätzung, 12- und 48-Monats-Grenzen."),
 ("Lose", "§ 14 Abs. 3 und 4, § 15 Abs. 4 und 5, § 16 Abs. 5 und 6: Kumulierung, Losgrenzen, 20-%-Grenze ohne Rundung."),
 ("Fälle", f"{len(cases)} Fälle: {len(certain)} sicher ({len(ober)} Ober-, {len(unter)} Unterschwellenbereich), {len(open_cases)} offen. {len(lot_cases)} Losfälle mit {len(lots)} Losen: {len(lots) - len(lot_open)} sicher, {len(lot_open)} offen. Alle Ergebnisse per <code>decide</code> geprüft."),
 ("Querverweise", f"{sum(audit['references'] for audit in demo.get('references', []))} innere Verweise in {len(demo.get('references', []))} Vorschriften gegen {sum(audit['inForce'] for audit in demo.get('references', []))} geltende Stellen geprüft; {sum(len(audit['dangling']) for audit in demo.get('references', []))} ohne geltendes Ziel, als Befund ausgewiesen."),
 ("Absätze und Ziffern", f"{euro(fine_total)} innere Verweise auf Absätze, Ziffern und Buchstaben geprüft; {fine_dangling} ohne geltendes Ziel, alle in den Vergabegesetzen und als Befund ausgewiesen."),
 ("Kalenderdaten", f"{calendar['total']['fassung']} Nennungen in den geltenden Fassungen und {euro(calendar['total']['verlauf'])} im Fassungsverlauf geprüft: {len(calendar['invalid'])} unmögliche Tage. Die {calendar['distinctInForce']} verschiedenen geltenden Daten prüft Lean."),
 ("Nachweise", f"{audited} Theoreme im Axiomaudit, nur <code>propext</code>, <code>Quot.sound</code> und <code>Classical.choice</code>; {len(theorems)} davon im Regelkatalog."),
])}

<h2 id="schaetzung">Geschätzter Auftragswert</h2>
{table(["Beispiel", "Angaben", "Geschätzter Wert"], estimation_rows, numeric=(2,))}

<h2 id="quellen">Quellen</h2>
<p>Alle Normtexte stammen aus dem Rechtsinformationssystem des Bundes, abgerufen über die OGD-RIS API v2.6 (Applikationen <code>BrKons</code> für Bundesrecht und <code>LrKons</code> für Landesrecht).
Je Gesetz sind die Fassung vom Stichtag und der gesamte Fassungsverlauf archiviert; außer Kraft getretene Paragraphen erklären die Nummernlücken der Fassung.</p>
{table(["Abkürzung", "Art", "Vorschrift", "Gesetzesnummer", "Dokumente Fassung / Verlauf", "Fassung vom", "Stammnummern", "außer Kraft", "Bericht"], source_rows, numeric=(3, 4, 6))}
<p class="reason">Die konsolidierte Fassung im RIS dient der Information und ist rechtlich nicht verbindlich.
Details: {link("docs/quellen.md")} und {link("sources/manifest.json")}.</p>
<details class="fold"><summary><span class="fold-title">Quellenarchiv aktualisieren</span></summary>
<p>Das Quellenarchiv ist nicht Teil dieser Website; es liegt im Repository. Dieses Skript ruft die Fassung aller Gesetze am heutigen Stichtag erneut ab,
vergleicht sie mit dem Archiv und archiviert eine neuere Fassung als eigenen Abruf, ohne den Normenstand des Modells zu ändern:</p>
<pre><code>git clone https://github.com/devskale/lean4austrianlaw
cd lean4austrianlaw
bash scripts/update_sources.sh                        # alle Gesetze am heutigen Stichtag
bash scripts/update_sources.sh --stichtag 2027-01-01 # Fassung zu einem späteren Stichtag
bash scripts/update_sources.sh --only "BVergG 2018"  # nur ein Gesetz</code></pre>
<p class="reason">Skripte: <a href="../../scripts/update_sources.sh">update_sources.sh</a> · <a href="../../scripts/fetch_sources.py">fetch_sources.py</a> ·
Erläuterung in {link("docs/quellen.md", "docs/quellen.md, Abschnitt Aktualisieren")}.</p>
</details>

<h2 id="querverweise">Querverweise</h2>
<p>Ein Gesetz nennt andere seiner Stellen: „§ 12 Abs. 1“, „§§ 14 und 15“, „Anhang I“. Ein Skript sammelt die Hinweise aus dem Text und ordnet sie:
innerlich (Ziel in derselben Vorschrift), äußere (Ziel in einem anderen Gesetz), zeitlich bestimmt („in der Fassung …“) oder Teil einer Änderungsanweisung.
Nur die innerlichen Verweise werden geprüft: Ihre Ziele werden als Zahlen in einem Suchbaum gesammelt, Lean beweist, dass der Baum sortiert ist und genau die geltenden Stellen trägt,
dass die Zahlen die Schlüssel unterscheiden, und dass jeder innere Verweis sein Ziel findet oder in der Liste ohne Ziel steht.</p>
{references_section(demo)}
<p class="reason">Die Spalte „äußere / zeitliche / Änderung“ zählt das Skript (gelesen, nicht bewiesen); geltende Stellen und Verweise ohne Ziel stehen in
<code>reports/demo.json</code> und sind Teil der bewiesenen Sätze. Der ABGB-Befund: § 870 verweist auf den 1938 außer Kraft getretenen § 55, § 904 auf den außer Kraft getretenen § 704, § 953 auf den außer Kraft getretenen § 952;
das RIS führt alle drei nur im Fassungsverlauf. Details: {link("docs/methodik.md", "Methodik, Prüfebene Querverweise")} und {link("docs/lean-nachweise.md")}.</p>

<h3>Absätze, Ziffern und Buchstaben</h3>
<p>Dieselbe Prüfung eine Ebene tiefer: Gibt es bei „§ 44 Abs. 2 Z 2“ auch die Z 2? Verweise ohne Paragraph („Abs. 2“) gelten für die Stelle, an der sie stehen.
Lean beweist, dass genau die genannten Verweise kein Ziel in der Liste der geltenden Stellen haben.</p>
{fine_references_section(demo)}
<p class="reason">Was als Verweis gilt und welche Stellen es gibt, liest ein Skript aus dem RIS-Text. Nicht geprüft sind Verweise auf andere Gesetze, auf einzelne Sätze und auf Anhänge sowie die Schluss- und Übergangsbestimmungen.
Ein Ziel, das noch besteht, aber einen anderen Inhalt bekommen hat, fällt nicht auf. Für Vergabeverfahren, die vor der Novelle 2026 eingeleitet wurden, gilt die frühere Rechtslage weiter (§ 376 Abs. 6 BVergG 2018, § 145 Abs. 7 BVergGVS 2012).
Fundstellen und frühere Fassungen im <a href="../../reports/verweise-fein.json">Bericht</a>.</p>

<h2 id="aussagen">Aussagen</h2>
<p>Jede Aussage ist an eine Fundstelle im archivierten RIS-Dokument gebunden. Das Zitat steht wörtlich an dieser Stelle; ein Skript prüft das beim Gesamtlauf.
Modellierte Aussagen tragen eine Regel in Lean; nur dokumentierte Aussagen markieren die Grenze des Modells.</p>
{statements_section(manifest)}

<h2 id="nachweise">Nachweise</h2>
<p>Die Axiomabhängigkeit jedes Satzes steht im {link("reports/axioms.txt", "Axiomprotokoll")}. Zulässig sind nur <code>propext</code>,
<code>Quot.sound</code> und <code>Classical.choice</code>. Die Fallergebnisse selbst sind durch <code>decide</code> geprüft.</p>
{proofs_section(demo, axioms)}

<h2 id="verlauf">Fassungsverlauf</h2>
<p>Für jedes Gesetz ist der gesamte Fassungsverlauf aus dem RIS archiviert: jede Fassung eines Paragraphen mit Inkrafttreten, Außerkrafttreten und der Novelle.
Die Tabellen zeigen die gebundenen Paragraphen, die durch die Novelle BGBl. I Nr. 8/2026 entfallenen §§ 94 und 182 BVergG 2018 sowie Beispiele aus dem ABGB.</p>
{history_section(manifest)}

<h2 id="beobachten">Beobachten</h2>
<ul>
{watch_list}
</ul>
<p class="reason">Siehe {link("NOTES.md")}.</p>

<h2 id="nachvollziehen">Nachvollziehen</h2>
<ul>
<li>{link("README.md")} mit Befehlen, {link("STATUS.md")} zum Arbeitsstand.</li>
<li>{link("reports/demo.md", "Fallbericht")}, {link("reports/demo.json", "JSON-Bericht")}, {link("reports/axioms.txt", "Axiomprotokoll")}.</li>
<li>Gesamtlauf: <code>bash scripts/verify.sh</code> baut, prüft Axiome, Quellen, Quellenbindung und Inventare und erzeugt diese Seite neu.</li>
</ul>

"""
    footer = f"""Rechtsstand {e(day(as_of))}. Keine Rechtsberatung, keine amtliche Auskunft. Eingaben in den Rechnern bleiben im Browser.<br>
<a href="https://github.com/devskale/lean4austrianlaw/issues">Fehler melden</a> · Code unter Apache-2.0 mit Ausnahmen laut <a href="{REPO}/NOTICE">NOTICE</a> · Rechtstexte aus dem RIS (CC BY 4.0) · erzeugt durch <code>scripts/render_site.py</code>"""
    evidence_side = "".join(
        f"<p>{group}</p><ul>" + "".join(f'<li><a href="#{mark}">{e(label)}</a></li>' for mark, label in entries) + "</ul>"
        for group, entries in [
            ("Ergebnisse", [("stand", "Stand"), ("methodik-kurz", "Methodik in Kürze"), ("schwellenwerte", "Schwellenwerte"), ("faelle", "Fälle"),
                            ("lose", "Lose"), ("nachweisalter", "Alter von Nachweisen"), ("signatur", "Signatur"), ("fristen", "Fristen"), ("streitfragen", "Streitfragen der Eignung"), ("befristung", "Mietrecht"), ("fremde-befunde", "Fremde Befunde"), ("grenzen", "Grenzen"),
                            ("vergleich", "Vergleich"), ("ausblick", "Ausblick")]),
            ("Nachweise", [("pruefung", "Was geprüft ist"), ("schaetzung", "Schätzung"), ("quellen", "Quellen"),
                           ("querverweise", "Querverweise"), ("aussagen", "Aussagen"), ("nachweise", "Sätze"),
                           ("verlauf", "Fassungsverlauf"), ("beobachten", "Beobachten")])])
    script = (ROOT / "scripts/rechner.js").read_text(encoding="utf-8")
    lease_script = (ROOT / "scripts/mietrechner.js").read_text(encoding="utf-8")

    def embedded(values):
        return json.dumps(values, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    # Früher stand alles auf einer Seite: alte Sprungmarken führen auf die Belegseite.
    redirect = ('if(location.hash&&!document.getElementById(decodeURIComponent(location.hash.slice(1))))'
                'location.replace("belege.html"+location.hash);')
    index_tail = (f'<script type="application/json" id="rechner-daten">{embedded(rechner)}</script>\n'
                  f'<script type="application/json" id="mietrechner-daten">{embedded(mietrechner)}</script>\n'
                  f"<script>\n{script}</script>\n<script>\n{lease_script}</script>\n<script>{redirect}</script>")
    pages = {"index.html": ("AustrianLegalLean – Österreichisches Recht zum Nachrechnen", "", index_body, index_tail),
             "belege.html": ("Belege – AustrianLegalLean", evidence_side, evidence_body, "")}
    ids = {name: set(re.findall(r'\bid="([^"]+)"', content[2])) | {"top", "main"} for name, content in pages.items()}

    def cross(name, html_text):
        """Sprungmarken auf die andere Seite ergänzen; eine Marke ohne Ziel ist ein Fehler."""
        other = next(candidate for candidate in pages if candidate != name)

        def target(match):
            mark = html.unescape(match[1])
            if mark in ids[name]:
                return match[0]
            if mark in ids[other]:
                return f'href="{other}#{match[1]}"'
            raise ValueError(f"{name}: Sprungmarke ohne Ziel: #{mark}")
        return re.sub(r'href="#([^"]+)"', target, html_text)

    description = ("Rechner zu den Schwellenwerten des BVergG 2018 und zur Mindestbefristung von Mietverträgen, Fehlersuche in "
                   "österreichischen Gesetzen: an das RIS gebunden, in Lean 4 geprüft.")
    return {name: page(name, title, css, cross(name, body), footer, cross(name, side), tail, description)
            for name, (title, side, body, tail) in pages.items()}


def main():
    demo = load("reports/demo.json", None)
    if demo is None:
        print("reports/demo.json fehlt; zuerst bash scripts/verify.sh ausführen.", file=sys.stderr)
        return 1
    manifest = load("sources/manifest.json", {})
    inventories = {}
    for item in manifest.get("sources", []):
        if item["role"] == "normative_source":
            name = f'reports/inventar-{file_slug(item["abbreviation"])}.json'
            inventories[item["id"]] = load(name, {})
    axioms = (ROOT / "reports/axioms.txt").read_text(encoding="utf-8") if (ROOT / "reports/axioms.txt").exists() else ""
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    main_pages = render(demo, manifest, inventories, axioms, demo["source"]["fassungVom"])
    for name, text in main_pages.items():
        (TARGET.parent / name).write_text(text, encoding="utf-8")
    pages = doc_pages(CSS)
    total = sum((TARGET.parent / page).stat().st_size for page in [*pages, *main_pages])
    print(f"Startseite, Belege und {len(pages)} Dokumentationsseiten: {euro(total)} Bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
