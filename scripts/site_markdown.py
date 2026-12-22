"""Markdown der Dokumentation nach HTML, mit Verweisen zwischen den Seiten der Website."""
import html
import re
from pathlib import Path

from site_parts import e

ROOT = Path(__file__).resolve().parents[1]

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
