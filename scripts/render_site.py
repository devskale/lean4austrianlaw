#!/usr/bin/env python3
"""Statische Website aus den Berichten erzeugen.

Schreibt `docs/site/index.html`: eine Seite ohne Fremdabhängigkeiten und ohne
JavaScript. Alle Zahlen stammen aus `reports/demo.json`, den Inventarberichten,
dem Axiomprotokoll und dem Quellenmanifest.
"""

import html
import json
import re
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "docs/site/index.html"


def e(text):
    return html.escape(str(text), quote=True)


def euro(amount):
    return f"{int(amount):,}".replace(",", "\u00a0")


def day(iso):
    return f"{int(iso[8:10])}.{int(iso[5:7])}.{iso[0:4]}" if iso else "–"


def table(headers, rows, numeric=()):
    """Tabellenzeilen; Spalten in `numeric` werden rechtsbündig."""
    head = "".join(f'<th class="num">{e(h)}</th>' if i in numeric else f"<th>{e(h)}</th>"
                   for i, h in enumerate(headers))
    body = "".join(
        "<tr>" + "".join(f'<td class="num">{cell}</td>' if i in numeric else f"<td>{cell}</td>"
                        for i, cell in enumerate(row)) + "</tr>"
        for row in rows)
    return f'<div class="scroll"><table><thead><tr>{head}</tr></thead><tbody>{body}</tbody></table></div>'


def case_table(cases, category, basis):
    """Falltabelle in sechs Spalten; offene Gründe stehen in einer eigenen Zeile."""
    rows = []
    for case in cases:
        kind = case["kindText"] + (" · Anhang XVI" if case["socialServices"] else "")
        cat = category(case)
        auftrag = e(kind) + (f'<div class="reason">{e(cat)}</div>' if cat != "–" else "")
        if case["valueLow"] == case["valueHigh"]:
            value = euro(case["valueLow"]) + " Euro"
        else:
            value = euro(case["valueLow"]) + " bis " + euro(case["valueHigh"]) + " Euro"
        schwelle = (e(" / ".join(candidate["text"] for candidate in case["candidates"]))
                    + f'<div class="reason">{e(basis(case))}</div>')
        rows.append(
            f'<tr><td><code>{e(case["id"])}</code></td><td>{auftrag}</td><td class="num">{e(day(case["on"]))}</td>'
            f'<td class="num">{e(value)}</td><td class="num">{schwelle}</td><td>{badge(case["finding"])}</td></tr>')
        if case["finding"]["status"] == "open" and case["finding"]["reasons"]:
            rows.append('<tr class="explain"><td colspan="6">Offen: '
                        + e("; ".join(case["finding"]["reasons"])) + "</td></tr>")
    head = "".join(f'<th class="num">{e(h)}</th>' if h in ("Stichtag", "Geschätzter Wert", "Schwellenwert")
                   else f"<th>{e(h)}</th>"
                   for h in ["Fall", "Auftrag", "Stichtag", "Geschätzter Wert", "Schwellenwert", "Ergebnis"])
    return (f'<div class="scroll"><table><thead><tr>{head}</tr></thead><tbody>{"".join(rows)}</tbody></table></div>')


def badge(finding):
    if finding["status"] == "certain":
        label = "Oberschwellenbereich" if finding["range"] == "ober" else "Unterschwellenbereich"
        return f'<span class="badge {e(finding["range"])}">{label}</span>'
    return '<span class="badge open">offen</span>'


def reasons(finding):
    if finding["status"] == "certain" or not finding["reasons"]:
        return ""
    return '<div class="reason">' + e("; ".join(finding["reasons"])) + "</div>"


REPO = "https://github.com/devskale/lean4austrianlaw/blob/main"


def link(path, text=None):
    """Verweis auf eine Repository-Datei: Markdown wird auf GitHub gerendert,
    andere Dateien liegen relativ zur ausgelieferten Website."""
    text = text or path.rsplit("/", 1)[-1]
    if path.endswith(".md"):
        return f'<a href="{REPO}/{e(path)}">{e(text)}</a>'
    return f'<a href="../../{e(path)}">{e(text)}</a>'


watch_list = "".join(
    f'<li><a href="{e(link)}">{e(name)}</a>: {e(text)}</li>' for name, link, text in [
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


def card(number, label):
    return f'<div class="card"><div class="n">{e(number)}</div><div class="l">{e(label)}</div></div>'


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
        blocks.append(
            f'<h3>§ {e(section["paragraph"])} {e(law)} · Dokument <code>{e(section["documentId"])}</code> · '
            f'{len(rows)} Aussagen</h3>'
            + table(["Aussage", "Fundstelle", "Zitat aus dem RIS-XML", "Status und Prämissen", "Regeln", "Fälle"],
                    rows, numeric=(5,)))
    return "".join(blocks)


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
        blocks.append(f'<h3>Regel <code>{e(rule["ruleId"])}</code> · {len(rows)} Nachweise</h3>'
                      + table(["Nachweis", "Axiome"], rows))
    rest = sorted((name for name in axioms_of if name not in listed_rules),
                  key=lambda name: (0 if ".Inventory." in name else 1 if "Date." in name else 2, name))
    rows = [(f"<code>{e(short(name))}</code>", axioms_cell(name)) for name in rest]
    blocks.append(f"<h3>Grundlagen und Inventarprüfung · {len(rows)} Nachweise</h3>"
                  + table(["Nachweis", "Axiome"], rows))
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
            f'<a href="https://www.ris.bka.gv.at/Dokumente/Bundesnormen/{e(record["id"])}/{e(record["id"])}.html">'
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


def render(demo, manifest, inventories, axioms, generated):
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
    source = demo["source"]
    paragraphs = sorted({section["paragraph"] for section in manifest.get("sections", [])})
    facts = demo["thresholds"]
    checked_facts = len([fact for fact in facts])

    names = {
        "central": "Liefer- und Dienstleistungsaufträge, in Anhang III genannte Auftraggeber (Z 1)",
        "other": "übrige Liefer- und Dienstleistungsaufträge (Z 3)",
        "works": "Bauaufträge (Z 4)",
        "socialServices": "Dienstleistungsaufträge gemäß Anhang XVI (Z 2)",
    }
    threshold_rows = [
        (names[fact["name"]], day(fact["validFrom"]) + (" (Gesetzestext)" if fact["statutory"] else ""),
         euro(fact["amount"]) + " Euro", f'<code>{e(fact["source"])}</code>')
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

    case_rows_html = case_table(cases, category, basis)

    lot_sections = []
    for case in lot_cases:
        kind = "Bauauftrag" if case["works"] else "Liefer- oder Dienstleistungsauftrag · " + evidence_text[case["annexIII"]]
        facts_line = (f"Gesamt {euro(case['lots'][0]['total'])} Euro · ausgewählt und unter der Losgrenze "
                      f"{euro(case['lots'][0]['selectedTotal'])} Euro · Losgrenze {euro(case['lots'][0]['limit'])} Euro · "
                      f"Auswahl zulässig: {'ja' if case['lots'][0]['selectionAdmissible'] else 'nein'} · "
                      f"Schwellenwert {' / '.join(candidate['text'] for candidate in case['candidates'])} Euro")
        rows = [(euro(lot["value"]) + " Euro", "ja" if lot["selected"] else "nein",
                 badge(lot["finding"]) + reasons(lot["finding"])) for lot in case["lots"]]
        lot_sections.append(
            f'<h3><code>{e(case["id"])}</code> · {e(kind)} · Stichtag {e(day(case["on"]))}</h3>'
            f'<p>{e(case["description"])}</p><p class="reason">{e(facts_line)}</p>'
            + table(["Los", "ausgewählt", "Bereich"], rows, numeric=(0,)))

    estimation_rows = [(f'<code>{e(item["id"])}</code>', e(item["description"]),
                        euro(item["value"]) + " Euro") for item in demo["estimations"]]

    source_rows = []
    for item in norm_sets:
        inventory = inventories.get(item["id"], {})
        lapsed = inventory.get("checked", {}).get("lapsed", {}).get("records")
        last = inventory.get("checked", {}).get("paragraph", {}).get("maxStem")
        inventory_link = (f'<a href="{REPO}/reports/inventar-{item["abbreviation"].lower().replace(" ", "")}.md">'
                          f'Inventar</a>') if inventory else "–"
        source_rows.append((
            e(item["abbreviation"]), e(item["law"]), f'<code>{e(item["gesetzesnummer"])}</code>',
            f'{item["fassungDocuments"]:,}'.replace(",", "\u00a0"), f'{item["documents"]:,}'.replace(",", "\u00a0"),
            e(item["fassungVom"]), e(f"bis § {last}" if last else "–"),
            e(str(lapsed) if lapsed is not None else "–"), inventory_link,
        ))

    css = """
:root { --ink:#1b1f23; --muted:#59626b; --line:#d9dee3; --soft:#f5f7f9; --accent:#0b5cad;
  --ober:#9a3412; --unter:#166534; --open:#7a5c00; }
* { box-sizing: border-box; }
html { scroll-behavior: smooth; }
body { margin:0; font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
  color:var(--ink); background:#fff; line-height:1.55; }
header, nav, main, footer { max-width: 72rem; margin: 0 auto; padding: 0 1.25rem; }
header { padding-top: 2rem; }
h1 { margin: 0 0 .25rem; font-size: 1.9rem; }
p.lede { font-size: 1.05rem; max-width: 46rem; }
nav { margin: 1rem 0 0; display:flex; flex-wrap:wrap; gap: .25rem 1.25rem; }
h2 { margin-top: 2.5rem; padding-top: .75rem; border-top: 1px solid var(--line); font-size: 1.3rem; }
h3 { margin: 1.75rem 0 .25rem; font-size: 1.05rem; }
.cards { display:grid; grid-template-columns: repeat(auto-fit, minmax(10rem, 1fr)); gap: .75rem; margin: 1.25rem 0; }
.card { background:var(--soft); border:1px solid var(--line); border-radius:.5rem; padding:.75rem 1rem; }
.card .n { font-size: 1.7rem; font-weight: 650; line-height: 1.2; }
.card .l { color:var(--muted); font-size: .95rem; }
table { border-collapse: collapse; width:100%; font-size:.95rem; margin:.75rem 0; }
th, td { border:1px solid var(--line); padding:.35rem .6rem; text-align:left; vertical-align:top; }
th { background:var(--soft); }
th.num, td.num { text-align:right; white-space:nowrap; }
code { background:var(--soft); padding:.05rem .3rem; border-radius:.25rem; font-size:.9em; }
.badge { display:inline-block; padding:.05rem .5rem; border-radius:.8rem; font-size:.85rem; font-weight:600; white-space:nowrap; }
.badge.ober { background:#fde8e2; color:var(--ober); }
.badge.unter { background:#dcf5e7; color:var(--unter); }
.badge.open { background:#fff4c2; color:var(--open); }
.badge.documented { background:#e9edf1; color:var(--muted); }
.reason { color:var(--muted); font-size:.9rem; margin-top:.2rem; }
.scroll { overflow-x:auto; }
tr.explain td { background:#fffaf0; color:var(--muted); font-size:.9rem; }
.note { background:var(--soft); border-left: 4px solid var(--accent); padding: .6rem .9rem; margin: .75rem 0; }
a { color: var(--accent); }
li { margin: .2rem 0; }
footer { color:var(--muted); font-size:.9rem; padding: 2rem 1.25rem 3rem; }
@media print { nav { display:none; } h2 { break-after: avoid; } }
"""

    document = f"""<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>AustrianLegalLean – Österreichisches Recht in Lean 4 geprüft</title>
<meta name="description" content="Schwellenwerte und Bereiche nach §§ 12 bis 16 BVergG 2018, an das RIS gebunden und in Lean 4 bewiesen.">
<style>{css}</style>
</head>
<body>
<header>
<h1>AustrianLegalLean</h1>
<p class="lede">Österreichisches Bundesrecht, an den im RIS archivierten Gesetzestext gebunden und in Lean 4 bewiesen.
Erster Gegenstand: Schwellenwerte und Bereichsbestimmung nach §§ 12 bis 16 BVergG 2018 (Fassung vom {e(day(source["fassungVom"]))}).</p>
</header>
<nav aria-label="Inhalt">
<a href="#stand">Stand</a><a href="#pruefung">Was geprüft ist</a><a href="#schwellenwerte">Schwellenwerte</a>
<a href="#faelle">Fälle</a><a href="#lose">Lose</a><a href="#schaetzung">Schätzung</a><a href="#quellen">Quellen</a>
<a href="#grenzen">Grenzen</a><a href="#aussagen">Aussagen</a><a href="#nachweise">Nachweise</a>
<a href="#verlauf">Fassungsverlauf</a><a href="#beobachten">Beobachten</a>
</nav>
<main>

<h2 id="stand">Stand</h2>
<div class="cards">
{card(len(cases), "Fälle, davon " + str(len(open_cases)) + " offen")}
{card(f"{len(lot_cases)} / {len(lots)}", "Losfälle / Lose, davon " + str(len(lot_open)) + " offen")}
{card(f"{len(modeled)} / {len(statements)}", "modellierte / erfasste Aussagen")}
{card(f"{len(theorems)} / {audited}", "Nachweise im Regelkatalog / im Axiomaudit")}
{card(len(norm_sets), "archivierte Gesetze aus dem RIS")}
</div>
<p class="reason">Normenstand <code>{e(source["sourceId"])}</code>, Sammelhash <code>{e(source["fassungAggregateSha256"][:16])}…</code>.
Jede Zahl auf dieser Seite stammt aus {link("reports/demo.json")}; die Rechtsfolgen sind von Lean bewiesen.</p>

<h2 id="pruefung">Was geprüft ist</h2>
{table(["Gegenstand", "Stand"], [
 ("Quellen", f"{len(norm_sets)} Gesetze aus dem RIS (Bundesrecht konsolidiert, OGD-RIS API), Fassung vom {e(source['fassungVom'])} und Fassungsverlauf; jede Datei per SHA-256 gebunden, offline geprüft."),
 ("Inventare", "Alle Gesetze in Lean geprüft: eindeutige Schlüssel, aufsteigende und lückenlose Paragraphennummern, Status."),
 ("Aussagen", f"{len(statements)} Aussagen in §§ {', '.join(paragraphs[:-1])} und {paragraphs[-1] if len(paragraphs) > 1 else paragraphs[0]} BVergG 2018 mit Fundstelle und Quellausschnitt; {len(modeled)} an Regeln gebunden, {len(statements) - len(modeled)} nur dokumentiert."),
 ("Schwellenwerte", f"§ 12 Abs. 1 mit den Fußnoten Anm. 1 bis 3: {checked_facts} Einträge, jeder Betrag im Wortlaut nachgewiesen; Stichtagsabhängigkeit bewiesen."),
 ("Bereich", "§ 12 Abs. 1 und 3: Ober- und Unterschwellenbereich, erschöpfend und gegenseitig ausschließend, Grenzfälle „mindestens“ und „nicht erreicht“."),
 ("Schätzung", "§ 13 Abs. 1 und 3, § 15 Abs. 1, § 16 Abs. 2: Wert ohne Umsatzsteuer, Stichtag der Schätzung, 12- und 48-Monats-Grenzen."),
 ("Lose", "§ 14 Abs. 3 und 4, § 15 Abs. 4 und 5, § 16 Abs. 5 und 6: Kumulierung, Losgrenzen, 20-%-Grenze ohne Rundung."),
 ("Fälle", f"{len(cases)} Fälle: {len(certain)} sicher ({len(ober)} Ober-, {len(unter)} Unterschwellenbereich), {len(open_cases)} offen. {len(lot_cases)} Losfälle mit {len(lots)} Losen: {len(lots) - len(lot_open)} sicher, {len(lot_open)} offen. Alle Ergebnisse per <code>decide</code> geprüft."),
 ("Nachweise", f"{audited} Theoreme im Axiomaudit, nur <code>propext</code>, <code>Quot.sound</code> und <code>Classical.choice</code>; {len(theorems)} davon im Regelkatalog."),
])}

<h2 id="schwellenwerte">Schwellenwerte nach Stichtag</h2>
<p>Der Gesetzestext von 2018 nennt 144 000, 221 000 und 5 548 000 Euro. Die Fußnoten zu § 12 Abs. 1 führen die geänderten Beträge mit Stichtag an.
Welcher Betrag gilt, hängt daher vom Stichtag ab: Am Stichtag einer Kundmachung gilt bereits der neue Betrag, am Tag davor noch der alte.</p>
{table(["Auftragsart", "ab", "Betrag", "Quelle im Manifest"], threshold_rows, numeric=(1, 2))}
<p class="reason">Die Fußnoten 2 und 3 nennen ihre Kundmachungsorgane nicht. Die Kundmachungen im Bundesgesetzblatt II sind nicht archiviert.</p>

<h2 id="faelle">Fälle</h2>
<p>Ein Fall nennt Auftragsart, Auftraggeberkategorie mit Beleglage, Stichtag und geschätzten Auftragswert. Das Ergebnis ist nur sicher, wenn es für
jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls gleich lautet; sonst bleibt es offen, und die Lücken werden benannt.</p>
{case_rows_html}
<p class="reason">Die Bezeichnungen Z 1, Z 3 und S beziehen sich auf Liefer- und Dienstleistungsaufträge (Z 1, Z 3) und Dienstleistungen nach Anhang XVI (S).
„?“ kennzeichnet eine ungeklärte, „!“ eine strittige Auftraggeberkategorie.</p>

<h2 id="lose">Lose</h2>
<p>Erreicht der kumulierte Wert aller Lose den Schwellenwert, gelten alle Lose als im Oberschwellenbereich, außer den vom Auftraggeber ausgewählten
Losen unter der Losgrenze (Bauaufträge 1 000 000 Euro, sonst 80 000 Euro), sofern ihr Wert 20 % des Gesamtwerts nicht übersteigt.</p>
{''.join(lot_sections)}

<h2 id="schaetzung">Geschätzter Auftragswert</h2>
{table(["Beispiel", "Angaben", "Geschätzter Wert"], estimation_rows, numeric=(2,))}

<h2 id="quellen">Quellen</h2>
<p>Alle Normtexte stammen aus dem Rechtsinformationssystem des Bundes, abgerufen über die OGD-RIS API v2.6 (Applikation <code>BrKons</code>).
Je Gesetz sind die Fassung vom Stichtag und der gesamte Fassungsverlauf archiviert; außer Kraft getretene Paragraphen erklären die Nummernlücken der Fassung.</p>
{table(["Abkürzung", "Gesetz", "Gesetzesnummer", "Dokumente Fassung", "Dokumente Verlauf", "Fassung vom", "Stammnummern", "außer Kraft", "Bericht"], source_rows, numeric=(3, 4, 6, 7))}
<p class="reason">Die konsolidierte Fassung im RIS dient der Information und ist rechtlich nicht verbindlich.
Details: {link("docs/quellen.md")} und {link("sources/manifest.json")}.</p>

<h2 id="grenzen">Grenzen</h2>
<p>{e(demo["scope"])}</p>
<div class="note">Die Auftragsart, die Einstufung nach Anhang XVI, die Auftraggeberkategorie und der geschätzte Auftragswert sind Fallprämissen.
Die fachjuristische Prüfung bleibt eigene Aufgabe.</div>
<ul>
<li>Wettbewerbe (§ 12 Abs. 2 und 3) und die Einschränkung für das Bundesministerium für Landesverteidigung sind nicht modelliert.</li>
<li>Die Wahl des Vergabeverfahrens und das Übergangsrecht der Novellen sind nicht Teil des Modells.</li>
<li>Die Schwellenwerte stammen aus den Fußnoten der konsolidierten RIS-Fassung.</li>
<li>Bei den Losen zählt ein ausgewähltes Los ab der Losgrenze nicht zur 20-%-Grenze; das ist eine ausgewiesene Lesart des Texts.</li>
</ul>
<p class="reason">Mehr in {link("docs/modell.md")}; wie wir Lean einsetzen, verglichen mit lean4germanlaw, Lexifina und offenesrecht.at: {link("docs/lean-nachweise.md", "docs/lean-nachweise.md")}.</p>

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
</main>
<footer>
Erzeugt am {e(generated)} durch <code>scripts/render_site.py</code> aus den Berichten im Repository.
Ohne JavaScript und ohne Fremdressourcen. Quellcode: <a href="https://github.com/devskale/lean4austrianlaw">github.com/devskale/lean4austrianlaw</a>.
</footer>
</body>
</html>
"""
    return document


def main():
    demo = load("reports/demo.json", None)
    if demo is None:
        print("reports/demo.json fehlt; zuerst bash scripts/verify.sh ausführen.", file=sys.stderr)
        return 1
    manifest = load("sources/manifest.json", {})
    inventories = {}
    for item in manifest.get("sources", []):
        if item["role"] == "normative_source":
            name = f'reports/inventar-{item["abbreviation"].lower().replace(" ", "")}.json'
            inventories[item["id"]] = load(name, {})
    axioms = (ROOT / "reports/axioms.txt").read_text(encoding="utf-8") if (ROOT / "reports/axioms.txt").exists() else ""
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    TARGET.write_text(render(demo, manifest, inventories, axioms, date.today().isoformat()), encoding="utf-8")
    print(f"{TARGET.relative_to(ROOT)}: {TARGET.stat().st_size:,} Bytes".replace(",", "\u00a0"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
