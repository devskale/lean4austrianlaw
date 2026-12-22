"""Bausteine der Website: Seitenrahmen, Tabellen, Aufklapper, Diagramme."""
import html
import re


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
            'zwei sind Lesart: Der Beweis zeigt, dass das Modell richtig rechnet, nicht, dass das Gesetz richtig gelesen ist.'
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


def card(number, label):
    return f'<div class="card"><div class="n">{e(number)}</div><div class="l">{e(label)}</div></div>'


NAVIGATION = [("index.html#rechner", "Vergabe"), ("index.html#mietrechner", "Mietvertrag"), ("index.html#befunde", "Befunde"),
              ("index.html#daten", "Daten"), ("methodik.html", "Methodik"), ("belege.html", "Belege"),
              ("https://github.com/devskale/lean4austrianlaw", "GitHub")]


def page(name, title, css, body, footer, side="", tail="", description=""):
    """Rahmen aller Seiten: Kopf mit Hauptnavigation, Inhalt, wahlweise ein Verzeichnis am Rand, Fuß."""
    links = "".join(f'<a href="{e(target)}"{" aria-current=page" if target == name else ""}>{e(label)}</a>'
                    for target, label in NAVIGATION)
    meta = f'<meta name="description" content="{e(description)}">\n' if description else ""
    body = re.sub(r"(§§?|Abs\.|Z|Nr\.) (?=\d)", "\\1\u00a0", body)  # Zitate und Beträge nicht umbrechen
    body = re.sub(r"(?<=\d) (?=%|\d{3}(?!\d))", "\u00a0", body)
    main = f'<main id="main" class="doc">\n{body}\n</main>'
    content = (f'<div class="wrap mit-rand">\n<nav class="rand" aria-label="Verzeichnis">{side}</nav>\n{main}\n</div>' if side
               else f'<div class="wrap">\n{main}\n</div>')
    return f"""<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title>
{meta}<meta name="color-scheme" content="light dark">
<style>
{css}</style>
</head>
<body id="top">
<a class="skip" href="#main">Zum Inhalt springen</a>
<header class="kopf"><div class="wrap"><a class="marke" href="index.html">AustrianLegalLean</a>
<nav aria-label="Hauptnavigation">{links}</nav></div></header>
{content}
<footer><div class="wrap">
{footer}
</div></footer>
{tail}
</body>
</html>
"""
