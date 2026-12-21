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
from datetime import date
from pathlib import Path

from fetch_sources import slug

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


def fold(summary, body, opened=False, hint=""):
    """Aufklappbarer Block ohne JavaScript; `summary` ist bereits HTML."""
    hint_html = f'<span class="fold-hint">{e(hint)}</span>' if hint else ""
    return (f'<details class="fold"{" open" if opened else ""}><summary><span class="fold-title">{summary}</span>'
            f'{hint_html}</summary>{body}</details>')


def case_table(cases, category, basis):
    """Falltabelle in sechs Spalten; offene Gründe stehen in einer eigenen Zeile."""
    rows = []
    for case in cases:
        kind = case["kindText"] + (" · Anhang XVI" if case["socialServices"] else
                                   " · Anhang XVI ungeklärt" if case["kind"] == "services" and case.get("annexXVI") == "unknown" else
                                   " · Anhang XVI strittig" if case["kind"] == "services" and case.get("annexXVI") == "disputed" else "")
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
PAGES = {
    "docs/intro.md": ("intro.html", "Intro"),
    "docs/methodik.md": ("methodik.html", "Methodik"),
    "docs/quellen.md": ("quellen.html", "Quellen"),
    "docs/modell.md": ("modell.html", "Modell und Grenzen"),
    "docs/lean-nachweise.md": ("lean-nachweise.html", "Lean-Nachweise im Vergleich"),
    "docs/review-bogen.md": ("review-bogen.html", "Review-Bogen"),
    "NOTES.md": ("notizen.html", "Beobachten"),
}


def link(path, text=None):
    """Verweis auf eine Repository-Datei: Dokumentation liegt als Seite der Website bereit,
    andere Dateien auf GitHub, Berichte relativ zur ausgelieferten Website."""
    text = text or path.rsplit("/", 1)[-1]
    if path in PAGES:
        return f'<a href="{PAGES[path][0]}">{e(text)}</a>'
    if path.endswith(".md"):
        return f'<a href="{REPO}/{e(path)}">{e(text)}</a>'
    return f'<a href="../../{e(path)}">{e(text)}</a>'


CSS = """
:root {
  --bg:#fbfcfd; --panel:#ffffff; --ink:#15202b; --muted:#5b6773; --line:#dde3e8; --soft:#eef2f5;
  --accent:#0b5cad; --accent-2:#0e7c86; --hero:#0f2233; --hero-ink:#eaf2f8; --hero-muted:#9fb3c2;
  --ober-bg:#fde6df; --ober:#9a3412; --unter-bg:#dcf3e6; --unter:#166534; --open-bg:#fff2c2; --open:#7a5600;
  --doc-bg:#e7ecf0; --focus:#8bbcf5; --c-ober:#f47230; --c-unter:#00b894; --c-open:#f2a600; color-scheme: light dark;
}
@media (prefers-color-scheme: dark) {
  :root {
    --bg:#0e1419; --panel:#151d24; --ink:#e6edf2; --muted:#9aa8b4; --line:#27333d; --soft:#1a242d;
    --accent:#74b5ff; --accent-2:#5fd3dd; --hero:#0a131a; --hero-ink:#eaf2f8; --hero-muted:#8fa3b3;
    --ober-bg:#4a2418; --ober:#ffb59d; --unter-bg:#143a26; --unter:#8ee2b4; --open-bg:#4a3b0a; --open:#ffd97a;
    --doc-bg:#26323c; --focus:#74b5ff; --c-ober:#e76624; --c-unter:#00a888; --c-open:#d28e05;
  }
}
* { box-sizing: border-box; }
html { scroll-behavior: smooth; -webkit-text-size-adjust: 100%; }
body { margin:0; font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
  color:var(--ink); background:var(--bg); line-height:1.6; font-size:16px; }
a { color: var(--accent); text-decoration-thickness: 1px; text-underline-offset: 2px; }
a:hover { text-decoration-thickness: 2px; }
:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; border-radius: 4px; }
.wrap { max-width: 74rem; margin: 0 auto; padding: 0 1.25rem; }
.skip { position:absolute; left:-999px; top: 0; background: var(--accent); color:#fff; padding:.5rem 1rem; z-index: 20; }
.skip:focus { left: 1rem; }
code { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, "Liberation Mono", monospace; font-size: .9em;
  background: var(--soft); padding: .08rem .35rem; border-radius: .3rem; }
pre { background: var(--soft); border: 1px solid var(--line); border-radius: .6rem; padding: .8rem 1rem; overflow-x: auto;
  font-size: .9rem; line-height: 1.5; }
pre code { background: none; padding: 0; }

.hero { background: linear-gradient(135deg, var(--hero) 0%, #16374f 60%, #1b4a5a 100%); color: var(--hero-ink); padding: 3.25rem 0 2.5rem; }
@media (prefers-color-scheme: dark) { .hero { background: linear-gradient(135deg, var(--hero) 0%, #102b3d 60%, #123f4a 100%); } }
.eyebrow { margin: 0 0 .75rem; font-size: .8rem; letter-spacing: .12em; text-transform: uppercase; color: var(--hero-muted); font-weight: 600; }
.hero h1 { margin: 0; font-size: clamp(2rem, 5vw, 3rem); line-height: 1.1; letter-spacing: -.01em; font-weight: 750; }
.hero .lede { margin: 1rem 0 0; max-width: 46rem; font-size: 1.1rem; color: var(--hero-ink); }
.hero .lede strong { color: #fff; }
.chips { list-style: none; margin: 1.5rem 0 0; padding: 0; display: flex; flex-wrap: wrap; gap: .5rem; }
.chips li { background: rgba(255,255,255,.12); border: 1px solid rgba(255,255,255,.22); color: var(--hero-ink);
  padding: .3rem .8rem; border-radius: 999px; font-size: .92rem; }
.chips li b { color: #fff; font-weight: 650; }
.hero-links { margin: 1.5rem 0 0; display: flex; flex-wrap: wrap; gap: .6rem; }
.button { display: inline-block; padding: .5rem 1rem; border-radius: .5rem; background: #fff; color: #0f2233; font-weight: 600; text-decoration: none; }
.button:hover { background: #eaf2f8; }
.button.ghost { background: transparent; color: var(--hero-ink); border: 1px solid rgba(255,255,255,.45); }
.button.ghost:hover { background: rgba(255,255,255,.1); }

.toc { position: sticky; top: 0; z-index: 10; background: color-mix(in srgb, var(--bg) 88%, transparent);
  backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px); border-bottom: 1px solid var(--line); }
.toc .wrap { display: flex; flex-wrap: wrap; align-items: baseline; gap: .1rem 1.1rem; padding-top: .55rem; padding-bottom: .55rem; }
.toc .group { font-size: .72rem; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--muted); }
.toc .break { flex-basis: 100%; height: 0; }
@media (max-width: 860px) { .toc .wrap { flex-wrap: nowrap; overflow-x: auto; scrollbar-width: none; white-space: nowrap;
  -webkit-mask-image: linear-gradient(90deg, #000 88%, transparent); mask-image: linear-gradient(90deg, #000 88%, transparent); padding-right: 2.5rem; }
  .toc .wrap::-webkit-scrollbar { display: none; } .toc .break { display: none; } .toc .group { margin-left: .4rem; } }
.totop { position: fixed; right: 1rem; bottom: 1rem; z-index: 11; width: 2.6rem; height: 2.6rem; display: grid; place-items: center;
  border-radius: 50%; background: var(--panel); border: 1px solid var(--line); color: var(--accent); text-decoration: none; font-size: 1.2rem;
  box-shadow: 0 2px 10px rgba(0,0,0,.12); }
.totop:hover { background: var(--accent); color: #fff; }
.card h3 { margin: 0 0 .4rem; } .card ul { margin: 0; padding-left: 1.1rem; }
.divider { display: flex; align-items: center; gap: 1rem; margin: 3.5rem 0 0; color: var(--muted); font-size: .78rem; font-weight: 700; letter-spacing: .1em; text-transform: uppercase; }
.divider::before, .divider::after { content: ""; flex: 1; height: 1px; background: var(--line); }
details.fold { padding: 0; margin: .7rem 0; overflow: hidden; }
details.fold > summary { list-style: none; display: flex; align-items: center; gap: .6rem; flex-wrap: wrap; padding: .65rem .95rem; color: var(--ink); }
details.fold > summary::-webkit-details-marker { display: none; }
details.fold > summary::before { content: "▸"; color: var(--accent); width: 1em; transition: transform .15s; }
details.fold[open] > summary::before { transform: rotate(90deg); }
details.fold > summary:hover { background: color-mix(in srgb, var(--accent) 7%, transparent); }
details.fold > summary:focus-visible { outline: 2px solid var(--accent); outline-offset: -2px; }
details.fold[open] > summary { border-bottom: 1px solid var(--line); }
.fold-title { font-weight: 650; } .fold-title code { font-weight: 500; }
.fold-hint { margin-left: auto; color: var(--muted); font-size: .88rem; font-weight: 400; display: flex; gap: .35rem; flex-wrap: wrap; align-items: center; }
details.fold > .scroll { border: 0; border-radius: 0; margin: 0; }
details.fold > p, details.fold > pre, details.fold > details { margin-left: .95rem; margin-right: .95rem; }
.lotgrid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: .9rem; margin: 1rem 0; align-items: start; }
.lotgrid .panel { margin: 0; padding: .85rem 1rem .4rem; }
.lotgrid h3 { margin: 0 0 .3rem; font-size: 1rem; }
.lotgrid p { margin: .3rem 0; font-size: .95rem; }
.lotgrid .scroll { margin: .6rem -1rem 0; border: 0; border-top: 1px solid var(--line); border-radius: 0; }
@media (max-width: 860px) { .lotgrid { grid-template-columns: 1fr; } }
.toc a { font-size: .93rem; text-decoration: none; color: var(--ink); padding: .15rem 0; border-bottom: 2px solid transparent; }
.toc a:hover { color: var(--accent); border-bottom-color: var(--accent); }

main { padding-bottom: 2rem; }
h2 { margin: 3rem 0 .75rem; font-size: 1.45rem; line-height: 1.25; letter-spacing: -.005em; display: flex; align-items: center; gap: .6rem;
  scroll-margin-top: 4rem; }
h2::before { content: ""; width: .9rem; height: .9rem; border-radius: .25rem; background: linear-gradient(135deg, var(--accent), var(--accent-2)); flex: none; }
h3 { margin: 2rem 0 .4rem; font-size: 1.08rem; scroll-margin-top: 4rem; }
p { max-width: 48rem; }
.lede-text { font-size: 1.05rem; }
.cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(11rem, 1fr)); gap: .8rem; margin: 1.25rem 0; }
.card { background: var(--panel); border: 1px solid var(--line); border-radius: .75rem; padding: .9rem 1.1rem;
  box-shadow: 0 1px 2px rgba(0,0,0,.04); position: relative; overflow: hidden; }
.card::before { content: ""; position: absolute; left: 0; top: 0; bottom: 0; width: 4px; background: linear-gradient(180deg, var(--accent), var(--accent-2)); }
.card .n { font-size: 1.85rem; font-weight: 700; line-height: 1.15; letter-spacing: -.01em; font-variant-numeric: tabular-nums; }
.card .l { color: var(--muted); font-size: .95rem; margin-top: .15rem; }
.scroll { overflow-x: auto; border: 1px solid var(--line); border-radius: .6rem; background: var(--panel); margin: .9rem 0; }
table { border-collapse: collapse; width: 100%; font-size: .94rem; }
th, td { border-bottom: 1px solid var(--line); border-collapse: separate; padding: .45rem .7rem; text-align: left; vertical-align: top; }
th { background: var(--soft); font-size: .8rem; letter-spacing: .05em; text-transform: uppercase; color: var(--muted); font-weight: 650;
  position: sticky; top: 0; }
tbody tr:nth-child(even) td { background: color-mix(in srgb, var(--soft) 45%, transparent); }
tbody tr:hover td { background: color-mix(in srgb, var(--accent) 7%, transparent); }
tr:last-child td { border-bottom: 0; }
th.num, td.num { text-align: right; white-space: nowrap; font-variant-numeric: tabular-nums; }
.badge { display: inline-block; padding: .1rem .6rem; border-radius: 999px; font-size: .84rem; font-weight: 600; white-space: nowrap; }
.badge.ober { background: var(--ober-bg); color: var(--ober); }
.badge.unter { background: var(--unter-bg); color: var(--unter); }
.badge.open { background: var(--open-bg); color: var(--open); }
.badge.documented { background: var(--doc-bg); color: var(--muted); }
.reason { color: var(--muted); font-size: .9rem; margin-top: .2rem; }
tr.explain td { background: color-mix(in srgb, var(--open-bg) 45%, transparent) !important; color: var(--ink); font-size: .92rem; }
.note { background: var(--panel); border: 1px solid var(--line); border-left: 4px solid var(--accent); border-radius: .6rem; padding: .7rem 1rem; margin: 1rem 0; max-width: 48rem; }
li { margin: .25rem 0; }
details { border: 1px solid var(--line); border-radius: .6rem; padding: .4rem .9rem; margin: .6rem 0; background: var(--panel); }
details[open] { padding-bottom: .6rem; }
summary { cursor: pointer; color: var(--accent); font-weight: 600; }
details > .scroll { border: 0; margin-bottom: 0; }
footer { color: var(--muted); font-size: .92rem; border-top: 1px solid var(--line); margin-top: 2rem; padding: 1.5rem 0 3rem; }
.hero-small { padding: 1.5rem 0 1.25rem; }
.hero-small .hero-links { margin: .25rem 0 0; }
.doc h1 { font-size: 2rem; margin: 1.75rem 0 .75rem; line-height: 1.2; }
.doc p, .doc pre { max-width: 48rem; }
.doc hr { border: 0; border-top: 1px solid var(--line); margin: 2rem 0; }
figure { margin: 1.25rem 0; }
figcaption { color: var(--muted); font-size: .9rem; margin-top: .5rem; max-width: 48rem; }
.fig-title { font-weight: 650; font-size: .98rem; margin: 0 0 .45rem; }
.panel { background: var(--panel); border: 1px solid var(--line); border-radius: .75rem; padding: 1rem 1.1rem; box-shadow: 0 1px 2px rgba(0,0,0,.04); }
.split { display: grid; grid-template-columns: repeat(auto-fit, minmax(17rem, 1fr)); gap: .8rem; }
.seg { display: flex; gap: 2px; height: 1.1rem; border-radius: 4px; overflow: hidden; }
.seg span { display: block; min-width: 3px; }
.s-ober { background: var(--c-ober); } .s-unter { background: var(--c-unter); } .s-open { background: var(--c-open); }
.legend { list-style: none; display: flex; flex-wrap: wrap; gap: .2rem 1.1rem; margin: .55rem 0 0; padding: 0; font-size: .9rem; color: var(--muted); }
.legend li { margin: 0; display: flex; align-items: center; gap: .4rem; }
.legend i { width: .7rem; height: .7rem; border-radius: 2px; display: inline-block; }
.legend b { color: var(--ink); font-variant-numeric: tabular-nums; }
.meters { display: grid; gap: .85rem; }
.meter .row { display: flex; flex-wrap: wrap; justify-content: space-between; gap: .1rem 1rem; font-size: .93rem; align-items: baseline; }
.meter .row span:last-child { color: var(--muted); font-variant-numeric: tabular-nums; white-space: nowrap; }
.meter .row b { color: var(--ink); }
.track { height: .5rem; background: var(--soft); border-radius: 999px; margin-top: .3rem; overflow: hidden; }
.track span { display: block; height: 100%; min-width: 3px; background: var(--accent); border-radius: 999px; }
.chain { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(5, 1fr); gap: 1.4rem; counter-reset: step; }
.chain li { margin: 0; position: relative; background: var(--panel); border: 1px solid var(--line); border-top: 4px solid var(--accent);
  border-radius: .6rem; padding: .7rem .8rem .8rem; font-size: .9rem; }
.chain li.read { border-top-color: var(--c-open); border-style: dashed; border-top-style: solid; }
.chain li:not(:last-child)::after { content: "→"; position: absolute; right: -1.15rem; top: 50%; transform: translateY(-50%); color: var(--muted); font-size: 1.1rem; }
.chain .k { display: block; font-weight: 700; font-size: 1rem; color: var(--ink); }
.chain .who { display: inline-block; margin: .3rem 0 .35rem; padding: .05rem .5rem; border-radius: 999px; font-size: .78rem; font-weight: 650;
  background: color-mix(in srgb, var(--accent) 14%, transparent); color: var(--accent); }
.chain li.read .who { background: var(--open-bg); color: var(--open); }
.chain .d { color: var(--muted); display: block; line-height: 1.4; }
@media (max-width: 860px) { .chain { grid-template-columns: 1fr; gap: 1.3rem; }
  .chain li:not(:last-child)::after { content: "↓"; right: auto; left: 50%; top: auto; bottom: -1.35rem; transform: translateX(-50%); } }
.steps { display: grid; grid-template-columns: repeat(auto-fit, minmax(17rem, 1fr)); gap: .8rem; }
.steps svg { width: 100%; height: auto; display: block; overflow: visible; }
.steps .line { fill: none; stroke: var(--accent); stroke-width: 2; stroke-linejoin: round; stroke-linecap: round; }
.steps .dot { fill: var(--accent); stroke: var(--panel); stroke-width: 2; }
.steps .axis { stroke: var(--line); stroke-width: 1; }
.steps text { font-size: 10.5px; fill: var(--muted); font-variant-numeric: tabular-nums; }
.steps text.v { fill: var(--ink); }
.steps text.now { fill: var(--ink); font-weight: 700; font-size: 11.5px; }
.sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }
.tag { display: inline-block; padding: .05rem .55rem; border-radius: 999px; font-size: .8rem; font-weight: 650; white-space: nowrap;
  background: color-mix(in srgb, var(--accent) 14%, transparent); color: var(--accent); }
.tag.read { background: var(--open-bg); color: var(--open); } .tag.mech { background: var(--doc-bg); color: var(--muted); }
.rechner { padding: 1.2rem 1.3rem; }
.rechner .felder { display: grid; grid-template-columns: repeat(auto-fit, minmax(17rem, 1fr)); gap: .9rem 1.2rem; align-items: end; }
.rechner label { display: grid; gap: .3rem; font-size: .95rem; font-weight: 600; }
.rechner label[hidden] { display: none; }
.rechner select, .rechner input { font: inherit; font-weight: 400; color: var(--ink); background: var(--bg); border: 1px solid var(--muted);
  border-radius: .45rem; padding: .5rem .6rem; width: 100%; min-height: 2.75rem; }
.ergebnis { border-top: 1px solid var(--line); margin-top: 1.2rem; padding-top: .6rem; min-height: 11rem; }
.rechner-kopf { margin: .5rem 0; } .rechner-kopf .badge { font-size: 1.15rem; padding: .3rem 1rem; }
.rechner-fehler { color: var(--open); font-weight: 600; }
@media (max-width: 640px) { .hero { padding: 2.25rem 0 1.75rem; } .cards { grid-template-columns: repeat(2, 1fr); } h2 { font-size: 1.3rem; } }
@media print { .toc, .hero-links, .skip { display: none; } .hero { background: #fff; color: #000; padding: 1rem 0; } .hero .lede, .chips li { color: #000; }
  h2 { break-after: avoid; } .scroll { overflow: visible; border: 0; } tbody tr:nth-child(even) td { background: #fff; } }
"""


def slug(title):
    """Anker einer Überschrift, wie GitHub ihn bildet."""
    cleaned = re.sub(r"[^\w\s-]", "", title.strip().lower(), flags=re.UNICODE)
    return re.sub(r"\s+", "-", cleaned)


def resolve_link(label, target, base):
    """Verweise innerhalb eines Dokuments auflösen."""
    if target.startswith(("http://", "https://", "mailto:")):
        return f'<a href="{e(target)}">{e(label)}</a>'
    path, _, anchor = target.partition("#")
    if not path:
        return f'<a href="#{e(anchor)}">{e(label)}</a>'
    try:
        relative_path = (ROOT / base / path).resolve().relative_to(ROOT).as_posix()
    except ValueError:
        return f'<a href="{REPO}/{e(path)}">{e(label)}</a>'
    if relative_path in PAGES:
        return f'<a href="{PAGES[relative_path][0]}{"#" + e(anchor) if anchor else ""}">{e(label)}</a>'
    return f'<a href="{REPO}/{e(relative_path)}">{e(label)}</a>'


def inline_markdown(text, base):
    """Code, Fettdruck und Verweise innerhalb eines Absatzes."""
    out = ""
    for token in re.split(r"(`[^`]+`)", text):
        if len(token) >= 2 and token.startswith("`") and token.endswith("`"):
            out += "<code>" + e(token[1:-1]) + "</code>"
        else:
            escaped = e(token)
            escaped = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", escaped)
            # Label und Ziel sind schon maskiert; resolve_link maskiert genau einmal.
            escaped = re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)",
                             lambda match: resolve_link(html.unescape(match.group(1)), html.unescape(match.group(2)),
                                                        base), escaped)
            escaped = re.sub(r"&lt;(https?://[^\s<>]+?)&gt;", r'<a href="\1">\1</a>', escaped)  # <https://…>
            out += escaped
    return out


def list_html(items, base):
    """Aufzählung mit einer Ebene verschachtelter Punkte."""
    out, depth = [], 0
    tag = "ol" if re.match(r"^\d+\. ", items[0]) else "ul"
    out.append(f"<{tag}>")
    for index, item in enumerate(items):
        match = re.match(r"^(\s*)(?:- |\* |\d+\. )(.*)$", item)
        level, text = len(match.group(1)) // 2, match.group(2)
        if index == 0:
            pass
        elif level > depth:
            out.append("<ul>")
        elif level < depth:
            out.append("</li></ul></li>")
        else:
            out.append("</li>")
        out.append("<li>" + inline_markdown(text, base))
        depth = level
    if items:
        if depth > 0:
            out.append("</li></ul>")
        out.append("</li>")
    out.append(f"</{tag}>")
    return "".join(out)


def markdown(text, base):
    """Die verwendete Teilmenge von Markdown: Überschriften, Absätze, Listen, Tabellen, Code, Verweise."""
    lines = text.split("\n")
    out, index = [], 0
    starts_block = re.compile(r"^(#{1,6} |\||```|- |\* |\d+\. )")
    while index < len(lines):
        line = lines[index]
        if not line.strip():
            index += 1
            continue
        if line.startswith("```"):
            index += 1
            buffer = []
            while index < len(lines) and not lines[index].startswith("```"):
                buffer.append(lines[index])
                index += 1
            index += 1
            out.append("<pre><code>" + e("\n".join(buffer)) + "</code></pre>")
        elif (heading := re.match(r"^(#{1,6}) (.*)$", line)):
            level, title = len(heading.group(1)), heading.group(2)
            if level == 1 and not out:
                out.append(f'<h1 id="{e(slug(title))}">{inline_markdown(title, base)}</h1>')
            else:
                level = max(level, 2)
                out.append(f'<h{level} id="{e(slug(title))}">{inline_markdown(title, base)}</h{level}>')
            index += 1
        elif line.startswith("|"):
            rows = []
            while index < len(lines) and lines[index].startswith("|"):
                rows.append([cell.strip() for cell in lines[index].strip().strip("|").split("|")])
                index += 1
            rows = [row for row in rows if not all(re.fullmatch(r":?-{3,}:?", cell) for cell in row)]
            head = "".join(f"<th>{inline_markdown(cell, base)}</th>" for cell in rows[0])
            body = "".join("<tr>" + "".join(f"<td>{inline_markdown(cell, base)}</td>" for cell in row) + "</tr>"
                           for row in rows[1:])
            out.append('<div class="scroll"><table><thead><tr>' + head + "</tr></thead><tbody>" + body
                       + "</tbody></table></div>")
        elif re.match(r"^(\s*)(- |\* |\d+\. )", line):
            items = []
            while index < len(lines) and re.match(r"^(\s*)(- |\* |\d+\. )", lines[index]):
                items.append(lines[index])
                index += 1
            out.append(list_html(items, base))
        elif re.fullmatch(r"-{3,}|\*{3,}", line.strip()):
            out.append("<hr>")
            index += 1
        else:
            buffer = [line]
            index += 1
            while index < len(lines) and lines[index].strip() and not starts_block.match(lines[index]) \
                    and not re.fullmatch(r"-{3,}|\*{3,}", lines[index].strip()):
                buffer.append(lines[index])
                index += 1
            out.append("<p>" + inline_markdown(" ".join(buffer), base) + "</p>")
    return "\n".join(out)


def doc_pages(css):
    """Dokumentation als Seiten der Website, mit gemeinsamer Gestaltung und Navigation."""
    nav = "".join(f'<a href="{target}">{e(label)}</a>' for target, label in PAGES.values())
    written = []
    for path, (target, label) in PAGES.items():
        source = ROOT / path
        if not source.exists():
            continue
        body = markdown(source.read_text(encoding="utf-8"), source.parent.relative_to(ROOT).as_posix())
        if path == "docs/methodik.md":
            body = re.sub(r"(<h2[^>]*>2\. Die Vertrauenskette</h2>)", lambda m: m.group(1) + chain_figure(), body, count=1)
        title = re.search(r"<h1[^>]*>(.*?)</h1>", body)
        heading = re.sub("<[^>]+>", "", title.group(1)) if title else label
        document = f"""<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>{e(heading)} – AustrianLegalLean</title>
<style>{css}</style>
</head>
<body>
<a class="skip" href="#main">Zum Inhalt springen</a>
<header class="hero hero-small">
<div class="wrap">
<p class="eyebrow">AustrianLegalLean · Dokumentation</p>
<p class="hero-links"><a class="button" href="index.html">Zur Startseite</a>
<a class="button ghost" href="https://github.com/devskale/lean4austrianlaw/blob/main/{e(path)}">Im Repository ansehen</a></p>
</div>
</header>
<nav class="toc" aria-label="Inhalt"><div class="wrap"><a href="index.html">Startseite</a>{nav}</div></nav>
<main id="main" class="wrap doc">
{body}
</main>
<footer><div class="wrap">
Quelle dieser Seite: <code>{e(path)}</code> im Repository, gerendert durch <code>scripts/render_site.py</code>.
</div></footer>
</body>
</html>
"""
        (TARGET.parent / target).write_text(document, encoding="utf-8")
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


CHAIN = [
    ("Quelle", "Maschine prüft", False, "RIS-Dokument als XML, mit SHA-256 archiviert. Ein Skript prüft Prüfsumme, Sammelhash und Zeitgrenzen."),
    ("Aussage", "Lesart", True, "Fundstelle und wörtliches Zitat. Dass das Zitat an der Stelle steht, prüft ein Skript; die Auswahl ist Lesung."),
    ("Definition", "Lesart", True, "Zahlen und Regeln in Lean, von Menschen geschrieben. Die Beträge liest Lean zusätzlich aus dem Wortlaut; die Regeln beweist niemand, sie sind nachlesbar."),
    ("Satz", "Lean-Kernel", False, "Eigenschaft der Definition für alle Eingaben, nur mit den drei Standardaxiomen."),
    ("Fall", "Lean-Kernel", False, "Konkrete Eingabe und Ergebnis, vom Kernel durchgerechnet."),
]


def chain_figure():
    """Vertrauenskette als Diagramm: fünf Glieder, Maschinenprüfung und Lesart unterschieden."""
    items = "".join(
        f'<li class="{"read" if reading else ""}"><span class="k">{e(name)}</span><span class="who">{e(who)}</span>'
        f'<span class="d">{e(text)}</span></li>' for name, who, reading, text in CHAIN)
    return ('<figure><ol class="chain">' + items + '</ol><figcaption>Die Vertrauenskette. Drei Glieder prüft eine Maschine, '
            'zwei sind Interpretation (gestrichelt): Der Beweis zeigt, dass das Modell richtig rechnet, nicht, dass das Gesetz richtig gelesen ist.'
            '</figcaption></figure>')


def outcome_bar(title, ober, unter, offen):
    """Verteilung der Ergebnisse als gegliederter Balken mit Legende und Zahlen."""
    parts = [("s-ober", "Oberschwellenbereich", ober), ("s-unter", "Unterschwellenbereich", unter), ("s-open", "offen", offen)]
    segments = "".join(f'<span class="{cls}" style="flex:{n}" title="{e(label)}: {n}"></span>' for cls, label, n in parts if n)
    legend = "".join(f'<li><i class="{cls}"></i>{e(label)} <b>{n}</b></li>' for cls, label, n in parts)
    return (f'<div class="panel"><p class="fig-title">{e(title)}</p><div class="seg" role="img" '
            f'aria-label="{e(title)}: {ober} Oberschwellenbereich, {unter} Unterschwellenbereich, {offen} offen">{segments}</div>'
            f'<ul class="legend">{legend}</ul></div>')


def meter(label, part, whole, unit):
    share = 100 * part / whole if whole else 0
    percent = f"{share:.1f}".replace(".", ",") if share < 10 or share > 99 and part != whole else f"{share:.0f}"
    count = f"{part:,}".replace(",", "\u00a0") + " von " + f"{whole:,}".replace(",", "\u00a0")
    return (f'<div class="meter"><div class="row"><span><b>{e(label)}</b></span><span>{count} {e(unit)} · {percent} %</span></div>'
            f'<div class="track"><span style="width:{share:.2f}%"></span></div></div>')


def year_fraction(iso):
    return int(iso[0:4]) + (int(iso[5:7]) - 1) / 12 + (int(iso[8:10]) - 1) / 365


def step_chart(title, facts, until):
    """Schwellenwert einer Auftragsart über die Zeit als Treppenlinie; jede Stufe ist beschriftet."""
    facts = sorted(facts, key=lambda fact: fact["validFrom"])
    width, height, left, right, top, bottom = 360, 170, 10, 296, 30, 138
    start, end = 2018.0, max(year_fraction(until), 2027.0)
    facts = [dict(fact) for fact in facts]
    low, high = min(f["amount"] for f in facts), max(f["amount"] for f in facts)
    span = (high - low) or 1
    def x(value):
        return left + (value - start) / (end - start) * (right - left)
    def y(value):
        return bottom - 14 - (value - low) / span * (bottom - 14 - top - 8)
    points, marks, labels = [], [], []
    edges = [year_fraction(f["validFrom"]) for f in facts] + [year_fraction(until)]
    for index, fact in enumerate(facts):
        x0, x1, level = x(edges[index]), x(edges[index + 1]), y(fact["amount"])
        points += [f"{x0:.1f},{level:.1f}", f"{x1:.1f},{level:.1f}"]
        last = index == len(facts) - 1
        tip = f'{euro(fact["amount"])} Euro ab {day(fact["validFrom"])}'
        marks.append(f'<circle class="dot" cx="{x0:.1f}" cy="{level:.1f}" r="4"><title>{e(tip)}</title></circle>')
        if last:
            labels.append(f'<text class="now" x="{x1 + 7:.1f}" y="{level + 4:.1f}">{euro(fact["amount"])}</text>')
        else:
            labels.append(f'<text class="v" x="{(x0 + x1) / 2:.1f}" y="{level - 8:.1f}" text-anchor="middle">{euro(fact["amount"])}</text>')
    ticks = "".join(
        f'<line class="axis" x1="{x(year):.1f}" y1="{bottom}" x2="{x(year):.1f}" y2="{bottom + 4}"/>'
        f'<text x="{x(year):.1f}" y="{bottom + 17}" text-anchor="middle">{year}</text>' for year in range(2018, int(end) + 1, 2))
    summary = "; ".join(f'ab {day(f["validFrom"])} {euro(f["amount"])} Euro' for f in facts)
    return (f'<div class="panel"><p class="fig-title">{e(title)}</p>'
            f'<svg viewBox="0 0 {width} {height}" role="img" aria-label="{e(title)}: {e(summary)}">'
            f'<line class="axis" x1="{left}" y1="{bottom}" x2="{right}" y2="{bottom}"/>{ticks}'
            f'<polyline class="line" points="{" ".join(points)}"/>{"".join(marks)}{"".join(labels)}</svg></div>')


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
        modeled = sum(1 for statement in section["statements"] if statement["status"] == "modeled")
        blocks.append(fold(
            f'§ {e(section["paragraph"])} {e(law)}',
            f'<p class="reason">Dokument <code>{e(section["documentId"])}</code></p>'
            + table(["Aussage", "Fundstelle", "Zitat aus dem RIS-XML", "Status und Prämissen", "Regeln", "Fälle"],
                    rows, numeric=(5,)),
            hint=f"{len(rows)} Aussagen · {modeled} modelliert"))
    return "".join(blocks)


def references_section(demo):
    """Querverweise: das Skript sammelt und ordnet ein, Lean prüft die inneren Verweise."""
    rows = []
    for audit in demo.get("references", []):
        report = ROOT / "reports" / f"verweise-{slug(audit['law'])}.json"
        kinds = json.loads(report.read_text(encoding="utf-8")).get("kinds", {}) if report.exists() else {}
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
                "url": f"https://www.ris.bka.gv.at/Dokumente/Bundesnormen/{section['documentId']}/{section['documentId']}.html"}
    if wanted - set(found):
        raise ValueError(f"Rechner: Quellen fehlen im Manifest: {sorted(wanted - set(found))}")
    return found


def calculator_form(data):
    """Formular des Rechners; ohne JavaScript bleibt der Hinweis auf die Tabelle."""
    def options(values):
        return "".join(f'<option value="{value}"{" selected" if chosen else ""}>{e(label)}</option>' for value, label, chosen in values)
    return f"""<div class="panel rechner">
<noscript><p>Der Rechner braucht JavaScript. Alle Beträge stehen auch als <a href="#schwellenwerte">Tabelle</a> bereit.</p></noscript>
<form id="rechner-form" hidden autocomplete="off">
<div class="felder">
<label>Was wird beschafft?<select name="kind">{options([("supplies", "Waren (Lieferauftrag)", True), ("services", "Dienstleistung", False), ("works", "Bauleistung", False)])}</select></label>
<label id="feld-xvi" hidden>Soziale oder andere besondere Dienstleistung nach Anhang XVI?<select name="annexXVI">{options([("no", "nein", True), ("yes", "ja", False), ("unknown", "weiß ich nicht", False)])}</select></label>
<label id="feld-iii">Ist der Auftraggeber in Anhang III genannt (zentrale Stellen des Bundes)?<select name="annexIII">{options([("unknown", "weiß ich nicht", True), ("yes", "ja", False), ("no", "nein", False)])}</select></label>
<label>Geschätzter Auftragswert ohne Umsatzsteuer, in Euro<input name="low" inputmode="decimal" value="150 000"></label>
<label>bis höchstens (nur bei einer Spanne)<input name="high" inputmode="decimal" placeholder="freilassen, wenn der Wert feststeht"></label>
<label>Stichtag (Zeitpunkt der Schätzung, § 13 Abs. 3)<input name="on" type="date" min="{data['periods'][0]['from']}"></label>
</div>
</form>
<div id="rechner-ergebnis" class="ergebnis" aria-live="polite"></div>
<p class="reason">Gilt für öffentliche Auftraggeber nach dem 2. Teil des BVergG 2018, nicht für Sektorenauftraggeber, Konzessionen und Wettbewerbe. Bei Losen zählt der Gesamtwert; für kleine Lose gibt es <a href="#lose">Ausnahmen</a>.
Die Beträge kommen aus dem Lean-Modell; den Vergleich im Browser gleichen wir bei jeder Veröffentlichung an {euro(data['checkedProbes'])} Prüffällen mit Lean ab. Keine Rechtsberatung.</p>
</div>"""


def lease_calculator_form(data):
    """Formular des Befristungsrechners; ohne JavaScript bleibt der Hinweis auf die Fälle."""
    def options(yes, no, chosen):
        return "".join(f'<option value="{value}"{" selected" if value == chosen else ""}>{e(label)}</option>'
                       for value, label in (("yes", yes), ("no", no), ("unknown", "weiß ich nicht")))
    return f"""<div class="panel rechner">
<noscript><p>Der Rechner braucht JavaScript. Durchgerechnete Beispiele stehen bei den <a href="#befristung">Mietfällen</a>.</p></noscript>
<form id="mietrechner-form" hidden autocomplete="off">
<div class="felder">
<label>Was wird gemietet?<select name="dwelling">{options("eine Wohnung", "Geschäftsräume", "yes")}</select></label>
<label>Ist die Befristung schriftlich vereinbart?<select name="written">{options("ja", "nein", "yes")}</select></label>
<label id="feld-unternehmer">Ist der Vermieter Unternehmer im Sinn des Konsumentenschutzgesetzes?<select name="entrepreneur">{options("ja", "nein", "unknown")}</select></label>
<label>Wann vereinbart? (Abschluss oder letzte vertragliche Verlängerung)<input name="agreedOn" type="date" min="{data['periods'][0]['from']}"></label>
<label>Dauer: volle Jahre<input name="years" inputmode="numeric" value="3"></label>
<label>und weitere volle Monate<input name="months" inputmode="numeric" value="0"></label>
</div>
</form>
<div id="mietrechner-ergebnis" class="ergebnis" aria-live="polite"></div>
<p class="reason">Vorausgesetzt ist, dass § 29 MRG für den Vertrag gilt. Ausgenommen sind nach § 1 Abs. 2 MRG zum Beispiel Häuser mit höchstens zwei Wohnungen, Dienstwohnungen und Ferienwohnungen.
Ob der Vermieter Unternehmer ist, prüft der Rechner nicht. Bei einer Verlängerung zählt nur deren Dauer; war schon die frühere Befristung unwirksam, erfasst er das nicht.
Die Fristen kommen aus dem Lean-Modell; den Vergleich im Browser gleichen wir bei jeder Veröffentlichung an {euro(data['checkedProbes'])} Prüffällen mit Lean ab. Unsere Lesart ist noch nicht juristisch geprüft. Keine Rechtsberatung.</p>
</div>"""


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
    laws = [item for item in norm_sets if item.get("lawType") in ("BG", "LG")]
    notices = [item for item in norm_sets if item.get("lawType") == "K"]
    ordinances = [item for item in norm_sets if item.get("lawType") == "V"]
    source = demo["source"]
    paragraphs = sorted({section["paragraph"] for section in manifest.get("sections", [])
                         if "bvergg2018" in section["sourceId"]}, key=int)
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
                    opened=opened, hint="" if opened else "aufklappen")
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
    bvergg_done = len({section["paragraph"] for section in manifest.get("sections", []) if bvergg and section["sourceId"] == bvergg["id"]})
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
        ("Umfang", f"6 Paragraphen inhaltlich, {len(audits)} Gesetze strukturell", "BGB §§ 1–2385 inventarisiert, 631 Normpakete", "3 235 128 Vorschriften", "114 geprüfte Paragraphen"),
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
        kind = "Bauauftrag" if case["works"] else "Dienstleistungsauftrag gemäß Anhang XVI" if case.get("socialServices") else "Liefer- oder Dienstleistungsauftrag · " + evidence_text[case["annexIII"]]
        facts_line = (f"Gesamt {euro(case['lots'][0]['total'])} Euro · ausgewählt und unter der Losgrenze "
                      f"{euro(case['lots'][0]['selectedTotal'])} Euro · Losgrenze {euro(case['lots'][0]['limit'])} Euro · "
                      f"Auswahl zulässig: {'ja' if case['lots'][0]['selectionAdmissible'] else 'nein'} · "
                      f"Schwellenwert {' / '.join(candidate['text'] for candidate in case['candidates'])} Euro")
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

    source_rows = []
    for item in norm_sets:
        inventory = inventories.get(item["id"], {})
        lapsed = inventory.get("checked", {}).get("lapsed", {}).get("records")
        last = inventory.get("checked", {}).get("paragraph", {}).get("maxStem")
        inventory_link = (f'<a href="{REPO}/reports/inventar-{slug(item["abbreviation"])}.md">'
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
<h2 id="rechner">Ober- oder Unterschwellenbereich?</h2>
<p class="lede-text">Ab einem bestimmten Auftragswert gelten im Vergaberecht die strengeren, EU-weiten Regeln. Der Rechner sagt, in welchen Bereich ein Auftrag fällt
und warum. Reichen die Angaben nicht, sagt er das auch.</p>
{calculator_form(rechner)}

<h2 id="mietrechner">Ist die Befristung des Mietvertrags wirksam?</h2>
<p class="lede-text">Wohnungen dürfen nur schriftlich und nicht beliebig kurz befristet werden. Für Befristungen ab 1.1.2026 sind es mindestens fünf Jahre, wenn der Vermieter Unternehmer ist, sonst drei.
Ist die Befristung zu kurz oder nur mündlich, gilt der Vertrag als unbefristet.</p>
{lease_calculator_form(mietrechner)}

<h2 id="befunde">Was wir im Gesetz gefunden haben</h2>
<p class="lede-text">Wir haben die inneren Verweise in {len(audits)} Gesetzen geprüft, vom Vergaberecht über das ABGB bis zu Mietrecht und sechs Bauordnungen: Gibt es die genannte Stelle noch? {len(faults)} Befunde halten wir für mutmaßliche Fehler. Drei Beispiele:</p>
<ul>
<li><b>BVergGVS 2012 § 112 Abs. 4</b> spricht von Rahmenvereinbarungen „gemäß § 30 Abs. 3 oder 4 Z 1“. § 30 Abs. 4 hat keine Z 1. Vermutlich ist § 130 gemeint, der genau das regelt.</li>
<li><b>BVergG 2018 § 151 Abs. 8</b> erklärt § 64 Abs. 6 für anwendbar. Diesen Absatz hat die Novelle 2026 mit 1. Oktober aufgehoben.</li>
<li><b>ABGB § 870</b> verweist auf § 55, der seit 1938 außer Kraft ist.</li>
</ul>
{fold(f"Alle {len(finding_rows)} Befunde mit Grundlage", finding_table, hint="Tabelle aufklappen")}
<p class="reason">Ob eine Stelle wirklich ein Fehler ist, entscheidet die fachjuristische Prüfung; die steht noch aus. Die Verweise auf § 44 Abs. 2 Z 2 BVergG 2018 hatte
<a href="https://github.com/haraldschilly/austrian-law-lean">austrian-law-lean</a> schon vor uns verzeichnet; dort sind über 600 Gesetze auf solche Verweise durchsucht.
Wie wir prüfen: <a href="#querverweise">Querverweise</a>.</p>

<h2 id="beweis">Was heißt hier „bewiesen“?</h2>
<p class="lede-text">Die Regeln stehen in <a href="https://lean-lang.org/">Lean 4</a>, einer Sprache mit eingebautem Beweisprüfer. Bei jedem Ergebnis steht, worauf es beruht:</p>
<div class="cards">
<div class="card"><h3><span class="tag">bewiesen</span></h3>Gilt für jede mögliche Eingabe, geprüft vom Lean-Kernel. Beispiel: Sagt das Modell „Oberschwellenbereich“, stimmt das für jeden in Betracht kommenden Schwellenwert und jeden Wert in der angegebenen Spanne.</div>
<div class="card"><h3><span class="tag mech">mechanisch</span></h3>Von einem Skript nachgerechnet. Beispiel: Jedes Zitat steht wörtlich an der genannten Stelle im RIS.</div>
<div class="card"><h3><span class="tag read">gelesen</span></h3>Eine Auslegung durch Menschen oder KI. Beispiel: was als „Los“ zählt. Hier können wir irren.</div>
</div>
<p class="reason">Der Beweis zeigt, dass das Modell richtig rechnet. Er zeigt nicht, dass wir das Gesetz richtig gelesen haben. Alle Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a>.</p>

<h2 id="daten">Weiterverwenden</h2>
{table(["Was", "Format", "Wofür"], [
 ("Schwellenwerte je Zeitraum und Auftragslage", '<a href="../../reports/rechner.json">JSON</a>', "eigene Werkzeuge; jeder Betrag mit Kennung seiner Quelle"),
 ("Mindestbefristung nach § 29 MRG je Zeitraum", '<a href="../../reports/mietrechner.json">JSON</a>', "eigene Werkzeuge; mit Kennung der Quellen"),
 (f"{len(cases)} Fälle und {len(lots)} Lose mit Ergebnis", '<a href="../../reports/demo.json">JSON</a>', "Vergleich mit eigenen Ergebnissen, auch von KI-Systemen"),
 (f"{len(finding_rows)} Befunde", '<a href="../../results/faults.csv">CSV</a>, <a href="../../results/faults.jsonl">JSONL</a>', "gemeinsames Format von awesome-formal-law"),
 ("Regeln und Beweise", '<a href="https://github.com/devskale/lean4austrianlaw">Lean 4 auf GitHub</a>', "prüfen, übernehmen, erweitern"),
])}
<p class="reason">Code unter Apache-2.0; einzelne Teile stammen aus einem Projekt ohne Lizenz und sind davon ausgenommen (<a href="https://github.com/devskale/lean4austrianlaw/blob/main/NOTICE">NOTICE</a>). Rechtstexte aus dem RIS (CC BY 4.0).</p>

<h2 id="umfang">Was das Projekt kann und was nicht</h2>
<ul>
<li>Inhaltlich bearbeitet sind {bvergg_done} von {bvergg_last} Paragraphen des BVergG 2018: die Schwellenwerte, der geschätzte Auftragswert und die Lose (§§ 12 bis 16). Auf Verweise geprüft sind {len(audits)} Gesetze.</li>
<li>Mietrecht (MRG) und Baurecht (Bauordnungen von Wien, Niederösterreich, Oberösterreich, Steiermark, Tirol und Kärnten) sind archiviert und auf ihre Struktur geprüft. Codiert ist daraus eine Regel: die <a href="belege.html#befristung">Mindestbefristung von Mietverträgen</a> (§ 29 MRG). Burgenland, Salzburg und Vorarlberg fehlen noch.</li>
<li>Nicht erfasst sind Sektorenauftraggeber, Konzessionen, Aufträge im Verteidigungsbereich, Wettbewerbe und die Wahl des Vergabeverfahrens.</li>
<li>Die juristische Durchsicht der Lesarten durch eine zweite Person steht aus. Wer das tun möchte: Der <a href="review-bogen.html">Review-Bogen</a> liegt bereit, Rückmeldungen gern als <a href="https://github.com/devskale/lean4austrianlaw/issues">Issue</a>.</li>
</ul>
<p>Alle Fälle, Nachweise, Quellen und Grenzen im Einzelnen: <a class="more" href="belege.html">Belege und Einzelheiten</a>.</p>
"""
    evidence_body = f"""
<h1>Belege und Einzelheiten</h1>
<h2 id="stand">Stand</h2>
<div class="cards">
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
<p class="lede-text">Bewiesen wird, was das Modell unter einer offen daliegenden Lesart folgt; nicht bewiesen wird die Lesart.
Fünf Ebenen prüfen das Archiv, das Inventar, die Aussagen, das Modell und die Querverweise, jede mit eigener Maschine und eigener Grenze.
Der Korpus folgt Regeln: die drei Vergabegesetze als Paket, das ABGB als Grundlage und Maßstab, Miet- und Baurecht als nächste Gebiete, weitere Vorschriften nur, wenn eine Frage sie verlangt.
Kurz und ohne Vorwissen: das <a href="intro.html">Intro</a>. Alles dazu in der <a href="methodik.html">Methodik</a>: Vertrauenskette, Korpusregeln und das, was ein schwächeres Modell übernehmen darf.</p>

<h2 id="schwellenwerte">Schwellenwerte nach Stichtag</h2>
<p class="lede-text">Der Gesetzestext von 2018 nennt 144 000, 221 000 und 5 548 000 Euro. Die Fußnoten zu § 12 Abs. 1 führen die geänderten Beträge mit Stichtag an.
Welcher Betrag gilt, hängt daher vom Stichtag ab: Am Stichtag einer Kundmachung gilt bereits der neue Betrag, am Tag davor noch der alte.</p>
{step_figure}
{fold(f"Alle {len(threshold_rows)} Einträge mit Betrag, Stichtag und Quellen", table(["Auftragsart", "ab", "Betrag", "Quelle im Manifest"], threshold_rows, numeric=(1, 2)), hint="Tabelle aufklappen")}
<p class="reason">Jeder Eintrag beruht auf drei Quellen: der Fußnote in § 12, dem Betrag in der Kundmachung und ihrem Anwendungstag („ab 1. Jänner … anzuwenden“).
Die Fußnoten 2 und 3 nennen ihre Kundmachungsorgane nicht; die fünf Schwellenwert-Kundmachungen (BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026, 215/2026) sind seit dem 10.12.2026 selbst archiviert.
Ihr Inkrafttreten im RIS (30.11.2019, 18.12.2021, 14.12.2023, 21.7.2026) ist der Tag der Kundmachung; die Anwendung beginnt nach ihrem Wortlaut jeweils am 1. Jänner.</p>

<h2 id="faelle">Fälle</h2>
<p class="lede-text">Ein Fall nennt Auftragsart, Auftraggeberkategorie mit Beleglage, Stichtag und geschätzten Auftragswert. Das Ergebnis ist nur sicher, wenn es für
jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls gleich lautet; sonst bleibt es offen, und die Lücken werden benannt.</p>
{case_rows_html}
<p class="reason">Z 1 und Z 3 bezeichnen Liefer- und Dienstleistungsaufträge nach der Auftraggeberkategorie, S Dienstleistungen nach Anhang XVI.
„?“ kennzeichnet eine ungeklärte, „!“ eine strittige Auftraggeberkategorie.</p>

<h2 id="lose">Lose</h2>
<p class="lede-text">Erreicht der kumulierte Wert aller Lose den Schwellenwert, gelten alle Lose als im Oberschwellenbereich, außer den vom Auftraggeber ausgewählten
Losen unter der Losgrenze (Bauaufträge 1 000 000 Euro, sonst 80 000 Euro), sofern ihr Wert 20 % des Gesamtwerts nicht übersteigt.</p>
<div class="lotgrid">{''.join(lot_sections)}</div>

<h2 id="befristung">Mietrecht: Mindestbefristung</h2>
<p class="lede-text">Endet ein befristeter Mietvertrag mit Ablauf der Zeit, oder gilt er als unbefristet? Bei Wohnungen verlangt § 29 MRG Schriftform und mindestens drei Jahre.
Für Befristungen, die seit 1.1.2026 vereinbart werden, sind es fünf Jahre, wenn der Vermieter Unternehmer ist. {len(leases)} Fälle, davon {lease_open} offen.</p>
{table(["Fall", "Sachverhalt", "vereinbart am", "Monate", "Vermieter Unternehmer", "Ergebnis"], lease_rows, numeric=(2, 3))}
<p class="reason">Bewiesen ist unter anderem: Ob der Vermieter Unternehmer ist, entscheidet genau dann, wenn eine Wohnung nach dem 31.12.2025 schriftlich auf mindestens drei und weniger als fünf Jahre vermietet wird.
{e(demo["leaseScope"])} Keine Rechtsberatung. Die Lesarten stehen im <a href="review-bogen.html">Review-Bogen</a> (L14 bis L16).</p>

<h2 id="fremde-befunde">Fremde Befunde nachgerechnet</h2>
<p class="lede-text">Das Projekt <a href="https://github.com/haraldschilly/austrian-law-lean">austrian-law-lean</a> führt eine Liste mutmaßlicher Fehler in österreichischen Gesetzen.
{len(foreign["results"])} Verweisstellen daraus haben wir an einem eigenen RIS-Abruf (Fassung vom {e(foreign["fassungVom"])}) geprüft: {sum(r["confirmed"] for r in foreign["results"])} bestätigt. Grundlage ist ein Skript, kein Lean-Beweis.</p>
{table(["Stelle", "Verweist auf", "Ergebnis"], foreign_rows)}
<p class="reason">Einzelheiten im <a href="../../reports/fremdbefunde.json">Bericht</a>. Die fünf fehlenden Ziele findet auch unsere eigene <a href="#querverweise">Prüfung auf Absatz- und Ziffernebene</a>, ohne die Stellen zu kennen. Gefunden hat die Stellen das andere Projekt. Geprüft ist die geltende Fassung; bei EPG § 19 und TEG ist nach dem dort angeführten Übergangsrecht auf ältere Fälle die frühere Fassung anzuwenden, in der es das Ziel gibt. Das Übergangsrecht haben wir nicht nachgeprüft.</p>

<h2 id="grenzen">Grenzen</h2>
<p class="lede-text">{e(demo["scope"])}</p>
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
<p class="lede-text">Drei Projekte arbeiten mit denselben Grundregeln: nur Lean-Kern, keine eigenen Axiome, Bewiesenes und Gelesenes getrennt.
Bei Ehrlichkeit und Nachvollziehbarkeit sind wir gleichauf oder besser, bei Umfang und Werkzeugen klar dahinter.</p>
{table(["", "Dieses Projekt", "lean4germanlaw", "Lexifina lean-us-law", "offenesrecht.at"], [(e(a), e(b), e(c), e(d), e(f)) for a, b, c, d, f in comparison_rows])}
<p class="reason">Stand 11.12.2026. Den Fehler-Explorer von Lexifina und große Teile der Startseite von offenesrecht.at konnten wir nicht abrufen; die Angaben dazu stammen aus README und API-Beschreibung.
Übernommen haben wir Abdeckung mit Nenner und Befunde mit Grundlage. Mehr in {link("docs/lean-nachweise.md")} und {link("NOTES.md")}.</p>

<h2 id="ausblick">Ausblick</h2>
<p class="lede-text">Zuerst kommt, was die Aussagekraft des Vorhandenen erhöht, dann der Ausbau. Die Reihenfolge folgt dem Abgleich mit der etablierten Praxis und dem Vergleich oben.</p>
<div class="cards">
<div class="card"><h3>Als Nächstes</h3><ul>
<li>Auftragsart als ungeklärte Tatsache; Sektorenauftraggeber und Konzessionen</li>
<li>Testfragen für KI-Systeme aus den Fällen; englische Kurzfassung</li>
</ul></div>
<div class="card"><h3>Danach</h3><ul>
<li>Gerüstwerkzeug, Satzkatalog und Arbeitsanleitung für weitere Paragraphen</li>
<li>Verhältnis der Novelle BGBl. I Nr. 8/2026 zur Vergabeverordnung klären</li>
</ul></div>
<div class="card"><h3>Größer</h3><ul>
<li>Juristische Durchsicht der Lesarten durch eine zweite Person; der <a href="review-bogen.html">Review-Bogen</a> liegt vor</li>
<li>Ausschlussgründe, Fristen, Zuschlag, Nachprüfungsverfahren</li>
<li>Rechtsprechung aus dem RIS als Anschlussquelle</li>
</ul></div>
</div>
<p class="reason">Vollständig in {link("STATUS.md", "Arbeitsstand und Ausblick")}.</p>

<p class="divider"><span>Belege</span></p>

<h2 id="pruefung">Was geprüft ist</h2>
{table(["Gegenstand", "Stand"], [
 ("Quellen", f"{len(laws)} Gesetze und {len(notices) + len(ordinances)} weitere Vorschriften aus dem RIS (Bundes- und Landesrecht konsolidiert, OGD-RIS API), Fassung vom {e(source['fassungVom'])} und Fassungsverlauf; jede Datei per SHA-256 gebunden, offline geprüft."),
 ("Inventare", "Alle Gesetze in Lean geprüft: eindeutige Schlüssel, aufsteigende und lückenlose Paragraphennummern, Status."),
 ("Aussagen", f"{len(statements)} Aussagen in §§ {', '.join(paragraphs[:-1])} und {paragraphs[-1] if len(paragraphs) > 1 else paragraphs[0]} BVergG 2018, in den Schwellenwert-Kundmachungen und in §§ 29 und 49k MRG mit Fundstelle und Quellausschnitt; {len(modeled)} an Regeln gebunden, {len(statements) - len(modeled)} nur dokumentiert."),
 ("Schwellenwerte", f"§ 12 Abs. 1 mit den Fußnoten Anm. 1 bis 3: {checked_facts} Einträge, jeder Betrag im Wortlaut nachgewiesen; Stichtagsabhängigkeit bewiesen. Lean liest Stichtag und Betrag selbst aus dem Wortlaut der Fußnoten und der Kundmachungen; ein Satz zeigt, dass die Tabelle dem Gelesenen gleicht."),
 ("Gegenprobe", f"Zweite Schwellenwert-Funktion in Lean, für jeden gültigen Tag gleich der ersten (bewiesen). Ein Python-Skript liest die Beträge aus dem Quellenmanifest und rechnet {len(demo['thresholds'])} Tabellenzeilen, {len(cases)} Fälle, {len(lots)} Lose und {len(leases)} Mietfälle unabhängig von Lean nach; alle Ergebnisse stimmen überein. Beide Fassungen stammen von derselben Hand."),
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
<p class="lede-text">Alle Normtexte stammen aus dem Rechtsinformationssystem des Bundes, abgerufen über die OGD-RIS API v2.6 (Applikationen <code>BrKons</code> für Bundesrecht und <code>LrKons</code> für Landesrecht).
Je Gesetz sind die Fassung vom Stichtag und der gesamte Fassungsverlauf archiviert; außer Kraft getretene Paragraphen erklären die Nummernlücken der Fassung.</p>
{table(["Abkürzung", "Art", "Vorschrift", "Gesetzesnummer", "Dokumente Fassung / Verlauf", "Fassung vom", "Stammnummern", "außer Kraft", "Bericht"], source_rows, numeric=(3, 4, 6))}
<p class="reason">Die konsolidierte Fassung im RIS dient der Information und ist rechtlich nicht verbindlich.
Details: {link("docs/quellen.md")} und {link("sources/manifest.json")}.</p>
<details class="fold"><summary><span class="fold-title">Quellenarchiv aktualisieren</span><span class="fold-hint">Anleitung aufklappen</span></summary>
<p class="lede-text">Das Quellenarchiv ist nicht Teil dieser Website; es liegt im Repository. Dieses Skript ruft die Fassung aller Gesetze am heutigen Stichtag erneut ab,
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
<p class="lede-text">Ein Gesetz nennt andere seiner Stellen: „§ 12 Abs. 1“, „§§ 14 und 15“, „Anhang I“. Ein Skript sammelt die Hinweise aus dem Text und ordnet sie:
innerlich (Ziel in derselben Vorschrift), äußere (Ziel in einem anderen Gesetz), zeitlich bestimmt („in der Fassung …“) oder Teil einer Änderungsanweisung.
Nur die innerlichen Verweise werden geprüft: Ihre Ziele werden als Zahlen in einem Suchbaum gesammelt, Lean beweist, dass der Baum sortiert ist und genau die geltenden Stellen trägt,
dass die Zahlen die Schlüssel unterscheiden, und dass jeder innere Verweis sein Ziel findet oder in der Liste ohne Ziel steht.</p>
{references_section(demo)}
<p class="reason">Die Spalte „äußere / zeitliche / Änderung“ zählt das Skript (gelesen, nicht bewiesen); geltende Stellen und Verweise ohne Ziel stehen in
<code>reports/demo.json</code> und sind Teil der bewiesenen Sätze. Der ABGB-Befund: § 870 verweist auf den 1938 außer Kraft getretenen § 55, § 904 auf den außer Kraft getretenen § 704, § 953 auf den außer Kraft getretenen § 952;
das RIS führt alle drei nur im Fassungsverlauf. Details: {link("docs/methodik.md", "Methodik, Prüfebene Querverweise")} und {link("docs/lean-nachweise.md")}.</p>

<h3>Absätze, Ziffern und Buchstaben</h3>
<p class="lede-text">Dieselbe Prüfung eine Ebene tiefer: Gibt es bei „§ 44 Abs. 2 Z 2“ auch die Z 2? Verweise ohne Paragraph („Abs. 2“) gelten für die Stelle, an der sie stehen.
Lean beweist, dass genau die genannten Verweise kein Ziel in der Liste der geltenden Stellen haben.</p>
{fine_references_section(demo)}
<p class="reason">Was als Verweis gilt und welche Stellen es gibt, liest ein Skript aus dem RIS-Text. Nicht geprüft sind Verweise auf andere Gesetze, auf einzelne Sätze und auf Anhänge sowie die Schluss- und Übergangsbestimmungen.
Ein Ziel, das noch besteht, aber einen anderen Inhalt bekommen hat, fällt nicht auf. Für Vergabeverfahren, die vor der Novelle 2026 eingeleitet wurden, gilt die frühere Rechtslage weiter (§ 376 Abs. 6 BVergG 2018, § 145 Abs. 7 BVergGVS 2012).
Fundstellen und frühere Fassungen im <a href="../../reports/verweise-fein.json">Bericht</a>.</p>

<h2 id="aussagen">Aussagen</h2>
<p class="lede-text">Jede Aussage ist an eine Fundstelle im archivierten RIS-Dokument gebunden. Das Zitat steht wörtlich an dieser Stelle; ein Skript prüft das beim Gesamtlauf.
Modellierte Aussagen tragen eine Regel in Lean; nur dokumentierte Aussagen markieren die Grenze des Modells.</p>
{statements_section(manifest)}

<h2 id="nachweise">Nachweise</h2>
<p class="lede-text">Die Axiomabhängigkeit jedes Satzes steht im {link("reports/axioms.txt", "Axiomprotokoll")}. Zulässig sind nur <code>propext</code>,
<code>Quot.sound</code> und <code>Classical.choice</code>. Die Fallergebnisse selbst sind durch <code>decide</code> geprüft.</p>
{proofs_section(demo, axioms)}

<h2 id="verlauf">Fassungsverlauf</h2>
<p class="lede-text">Für jedes Gesetz ist der gesamte Fassungsverlauf aus dem RIS archiviert: jede Fassung eines Paragraphen mit Inkrafttreten, Außerkrafttreten und der Novelle.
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
    footer = f"""<footer><div class="wrap">
Erzeugt am {e(generated)} durch <code>scripts/render_site.py</code> aus den Berichten im Repository. Keine Rechtsberatung, keine amtliche Auskunft.
Ohne Fremdressourcen; Eingaben in den Rechnern bleiben im Browser. Fehler melden: <a href="https://github.com/devskale/lean4austrianlaw/issues">Issues</a>. Quellcode: <a href="https://github.com/devskale/lean4austrianlaw">github.com/devskale/lean4austrianlaw</a>, Apache-2.0 mit Ausnahmen laut <a href="https://github.com/devskale/lean4austrianlaw/blob/main/NOTICE">NOTICE</a>; Rechtstexte aus dem RIS (CC BY 4.0).
</div></footer>"""
    index_hero = f"""<header class="hero">
<div class="wrap">
<p class="eyebrow">AustrianLegalLean · Law as Code für Österreich</p>
<h1>Vergaberecht zum Nachrechnen</h1>
<p class="lede">Wir übersetzen österreichisches Recht in geprüften Code. Jedes Ergebnis führt zurück zum Wortlaut im RIS, und was nicht feststeht, bleibt <strong>offen</strong>.</p>
<p class="hero-links">
<a class="button" href="#rechner">Vergaberechner</a>
<a class="button" href="#mietrechner">Mietrechner</a>
<a class="button ghost" href="#befunde">Befunde</a>
<a class="button ghost" href="#daten">Daten</a>
<a class="button ghost" href="https://github.com/devskale/lean4austrianlaw">GitHub</a>
</p>
</div>
</header>"""
    index_nav = """<a href="#rechner">Vergaberechner</a><a href="#mietrechner">Mietrechner</a><a href="#befunde">Befunde</a><a href="#beweis">Was „bewiesen“ heißt</a><a href="#daten">Daten</a>
<a href="#umfang">Umfang</a><a href="intro.html">Intro</a><a href="methodik.html">Methodik</a><a href="belege.html">Belege</a>"""
    evidence_hero = """<header class="hero hero-small">
<div class="wrap">
<p class="eyebrow">AustrianLegalLean · Belege</p>
<p class="hero-links"><a class="button" href="index.html">Zur Startseite</a></p>
</div>
</header>"""
    evidence_nav = """<a href="index.html">Startseite</a>
<span class="group">Ergebnisse</span><a href="#stand">Stand</a><a href="#schwellenwerte">Schwellenwerte</a><a href="#faelle">Fälle</a><a href="#lose">Lose</a>
<a href="#fremde-befunde">Fremde Befunde</a><a href="#grenzen">Grenzen</a><a href="#vergleich">Vergleich</a><a href="#ausblick">Ausblick</a>
<span class="break"></span>
<span class="group">Belege</span><a href="#pruefung">Was geprüft ist</a><a href="#schaetzung">Schätzung</a><a href="#quellen">Quellen</a>
<a href="#querverweise">Querverweise</a><a href="#aussagen">Aussagen</a><a href="#nachweise">Nachweise</a>
<a href="#verlauf">Fassungsverlauf</a><a href="#beobachten">Beobachten</a><a href="methodik.html">Methodik</a>"""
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
    pages = {"index.html": ("AustrianLegalLean – Vergaberecht zum Nachrechnen", index_hero, index_nav, index_body, index_tail),
             "belege.html": ("Belege – AustrianLegalLean", evidence_hero, evidence_nav, evidence_body, "")}
    ids = {name: set(re.findall(r'\bid="([^"]+)"', page[3])) | {"top", "main"} for name, page in pages.items()}

    def cross(name, html_text):
        """Sprungmarken auf die andere Seite ergänzen; eine Marke ohne Ziel ist ein Fehler."""
        other = next(page for page in pages if page != name)

        def target(match):
            mark = html.unescape(match[1])
            if mark in ids[name]:
                return match[0]
            if mark in ids[other]:
                return f'href="{other}#{match[1]}"'
            raise ValueError(f"{name}: Sprungmarke ohne Ziel: #{mark}")
        return re.sub(r'href="#([^"]+)"', target, html_text)

    return {name: f"""<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="Rechner zu den Schwellenwerten des BVergG 2018 und zur Mindestbefristung von Mietverträgen, Fehlersuche in österreichischen Gesetzen: an das RIS gebunden, in Lean 4 geprüft.">
<meta name="color-scheme" content="light dark">
<style>{css}</style>
</head>
<body id="top">
<a class="skip" href="#main">Zum Inhalt springen</a>
{cross(name, hero)}
<nav class="toc" aria-label="Inhalt"><div class="wrap">
{cross(name, nav)}
</div></nav>
<a class="totop" href="#top" aria-label="Nach oben" title="Nach oben">↑</a>
<main id="main" class="wrap{' doc' if name != 'index.html' else ''}">
{cross(name, body)}
</main>
{footer}
{tail}
</body>
</html>
""" for name, (title, hero, nav, body, tail) in pages.items()}


def main():
    demo = load("reports/demo.json", None)
    if demo is None:
        print("reports/demo.json fehlt; zuerst bash scripts/verify.sh ausführen.", file=sys.stderr)
        return 1
    manifest = load("sources/manifest.json", {})
    inventories = {}
    for item in manifest.get("sources", []):
        if item["role"] == "normative_source":
            name = f'reports/inventar-{slug(item["abbreviation"])}.json'
            inventories[item["id"]] = load(name, {})
    axioms = (ROOT / "reports/axioms.txt").read_text(encoding="utf-8") if (ROOT / "reports/axioms.txt").exists() else ""
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    main_pages = render(demo, manifest, inventories, axioms, date.today().isoformat())
    for name, text in main_pages.items():
        (TARGET.parent / name).write_text(text, encoding="utf-8")
    pages = doc_pages(CSS)
    total = sum((TARGET.parent / page).stat().st_size for page in [*pages, *main_pages])
    print(f"Startseite, Belege und {len(pages)} Dokumentationsseiten: {total:,} Bytes".replace(",", "\u00a0"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
