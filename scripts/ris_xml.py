"""Lesen der RIS-XML-Dokumente (Bundes- und Landesrecht konsolidiert).

Ein Dokument entspricht einer Dokumentationseinheit (Paragraph, Anlage,
angefügte Bestimmung). Die Nutzdaten stehen in einem einzigen ``abschnitt``.
Nur Elemente mit ``ct="text"`` gehören zum Normtext. Kopfdaten, Schlagworte
und redaktionelle Anmerkungen des RIS sind davon getrennt.

Die unterstützte Auszeichnung ist abschließend aufgezählt. Eine unbekannte
Form führt zu einem Fehler, damit künftige Änderungen der Schnittstelle nicht
stillschweigend im Text verschwinden.
"""

import re
import xml.etree.ElementTree as ET

NAMESPACE = "{http://www.bka.gv.at}"

# Blockelemente des Normtexts in einem abschnitt.
BLOCKS = {"ueberschrift", "absatz", "abstand", "liste", "table", "schluss", "schlussteil"}
# Inline-Auszeichnung im Fließtext.
INLINE = {"gldsym", "b", "i", "super", "sub", "tab", "span", "nbsp", "br", "gdash", "n", "link", "symbol", "en", "bdash", "u", "feld"}
# Leere Elemente, die für einen Zwischenraum stehen.
SPACES = {"nbsp", "tab", "en"}
# Kopffelder und redaktionelle Hinweise außerhalb des Normtexts.
OTHER = {"kzinhalt", "fzinhalt", "inhaltsvz"}
# Vorspann im Dokumentkopf (§ 0) des Landesrechts: Inhaltsverzeichnis, Promulgationsklausel.
VORSPANN = {"Sonstige textteile", "prae_promul"}
ABSATZ_TYPEN = {"abs", "erltext", "satz", "promkleinlsatz"}
UEBERSCHRIFT_TYPEN = {"para", "g1", "g2", "g1min", "art", "kap", "anlage", "erll"}
GLIEDERUNG = {"g1": 1, "kap": 2, "g1min": 3, "g2": 4}
LISTEN = {"liste", "ziffernliste", "aufzaehlung", "literaliste", "erlliste", "strichliste",
          "subliteraliste", "betragliste"}


def local(tag):
    return tag.replace(NAMESPACE, "")


def normalized(text):
    """Leerraum vereinheitlichen, auch geschützte und schmale Leerzeichen."""
    return " ".join(text.split())


def element_text(element):
    return normalized("".join(element.itertext()))


class Repealed(Exception):
    pass


def _inline_text(element, skip_symbol=False):
    """Text mit Inline-Auszeichnung; ``nbsp`` und ``tab`` werden zu Leerzeichen.

    Die Nummer eines Aufzählungspunkts steht im Element ``symbol`` und wird für
    den Punkttext übersprungen.
    """
    parts = [element.text or ""]
    for child in element:
        tag = local(child.tag)
        if tag not in INLINE:
            raise ValueError(f"Unbekannte Textauszeichnung <{tag}> in einem Textknoten.")
        if not (skip_symbol and tag == "symbol"):
            parts.append(" " if tag in SPACES else "-" if tag == "bdash" else _inline_text(child))
        parts.append(child.tail or "")
    return "".join(parts)


def _items(liste, level=1):
    """Punkte einer Liste in Dokumentreihenfolge.

    Eine Aufzählung trägt ihre Ebene im Attribut ``ebene``. Unterpunkte folgen
    als eigene Aufzählung höherer Ebene unmittelbar nach dem übergeordneten
    Punkt. Ein ``schlussteil`` setzt eine Fußnote fort.
    """
    items = []
    for child in liste:
        tag = local(child.tag)
        if tag in LISTEN:
            if child.get("ebene"):
                level = int(child.get("ebene"))
            items.extend(_items(child, level))
        elif tag == "listelem":
            symbol = ""
            for part in child:
                if local(part.tag) == "symbol":
                    symbol = element_text(part)
            items.append(Item(level, symbol, normalized(_inline_text(child, skip_symbol=True)),
                              _inline_text(child, skip_symbol=True)))
        elif tag in {"schluss", "schlussteil", "kopf"}:
            items.append(Item(level, "", element_text(child), _inline_text(child)))
        else:
            raise ValueError(f"Unbekannter Listenbestandteil <{tag}>.")
    return items


class Item:
    """Ein Aufzählungs-, Gliederungs- oder Fußnotenpunkt."""

    def __init__(self, level, symbol, text, raw):
        self.level = level
        self.symbol = symbol
        self.text = text
        self.raw = raw

    def __repr__(self):
        return f"Item({self.level}, {self.symbol!r}, {self.text[:40]!r})"


class Block:
    """Ein Textblock: Absatz, Überschrift, Tabelle oder Zwischenstück."""

    def __init__(self, kind, text, typ=None, items=None, align=None, origin=""):
        self.kind = kind
        self.text = text
        self.typ = typ
        self.items = items or []
        self.align = align
        self.origin = origin

    def __repr__(self):
        return f"Block({self.kind}, {self.typ}, {self.text[:40]!r}, {len(self.items)} Items)"


def _cell_text(cell):
    """Text einer Tabellenzelle; Zeilenumbruch und neuer Absatz trennen Wörter ("1. Teil", "Regelungsgegenstand")."""
    parts = []

    def collect(element):
        if local(element.tag) in {"br", "absatz", "ueberschrift"}:
            parts.append(" ")
        parts.append(element.text or "")
        for child in element:
            collect(child)
            parts.append(child.tail or "")

    collect(cell)
    return normalized("".join(parts))


def _table_text(table):
    rows = []
    for row in table.iter(f"{NAMESPACE}tr"):
        cells = [_cell_text(cell) for cell in row.iter(f"{NAMESPACE}td")]
        rows.append(" | ".join(cells))
    return " ; ".join(rows)


def read_blocks(abschnitt):
    """Textblöcke eines Dokuments in Dokumentreihenfolge.

    Kopfdaten ohne ``ct`` und redaktionelle Hinweise sind vom Normtext getrennt.
    In 2015 konvertierten Dokumenten steht die Randüberschrift zentriert am
    Anfang, getrennt durch einen Leerraum vom Text.
    """
    blocks = []
    for element in abschnitt:
        tag = local(element.tag)
        ct = element.get("ct")
        if tag in OTHER or ct in VORSPANN or (ct is None and tag not in {"liste", "table"}) \
                or (tag == "absatz" and ct not in {"text", "beachte", "anmerkung"}):
            continue  # Kopfdaten wie Kurztitel, Inkrafttretensdatum, Dokumentnummer
        if tag == "abstand":
            blocks.append(Block("space", "", ct))  # Leerraum vor Text, Hinweis oder Präambel
        elif ct in {"beachte", "anmerkung"}:
            if tag != "absatz":
                raise ValueError(f"Unbekannter Hinweisknoten <{tag} ct={ct}>.")
            blocks.append(Block("note", element_text(element), ct))
        elif tag == "ueberschrift":
            typ = element.get("typ")
            if ct != "text" or typ not in UEBERSCHRIFT_TYPEN:
                raise ValueError(f"Unbekannte Überschriftenart {typ!r} mit ct={ct!r}.")
            blocks.append(Block("heading", element_text(element), typ))
        elif tag == "absatz" and ct == "text":
            typ = element.get("typ")
            if typ == "abbobj":  # Abbildung: Die Bilddatei wird nicht archiviert, eine Beschriftung ist Normtext.
                blocks.append(Block("figure", ""))
                for binary in element.findall(f"{NAMESPACE}binary"):
                    binary.clear()
                    binary.tag = f"{NAMESPACE}nbsp"
                typ = "satz"
                if not element_text(element):
                    continue
            if typ not in ABSATZ_TYPEN:
                raise ValueError(f"Unbekannter Absatztyp {typ!r}.")
            blocks.append(Block("absatz", _inline_text(element), typ, align=element.get("halign")))
        elif tag == "liste" and ct is None:
            blocks.append(Block("liste", "", None, _items(element)))
        elif tag == "table" and ct is None:
            blocks.append(Block("table", _table_text(element), None))
        elif tag in {"schluss", "schlussteil"} and ct == "text":
            blocks.append(Block("schluss", element_text(element), None))
        else:
            raise ValueError(f"Unbekannter Knoten <{tag} ct={ct}> im Normtext.")
    # Zentrierte Erläuterungstexte vor dem ersten Leerraum: Randüberschrift.
    leading = 0
    while leading < len(blocks) and blocks[leading].kind == "absatz" \
            and blocks[leading].typ == "erltext" and blocks[leading].align == "c":
        leading += 1
    if leading and leading < len(blocks) and blocks[leading].kind == "space" \
            and not any(block.kind == "heading" and block.typ == "para" for block in blocks):
        title = normalized(" ".join(block.text for block in blocks[:leading]))
        blocks = [Block("heading", title, "para", origin="rand")] + blocks[leading + 1:]
    return blocks


def parse(data):
    """Ein RIS-XML-Dokument lesen."""
    root = ET.fromstring(data)
    if root.tag != f"{NAMESPACE}risdok":
        raise ValueError("Kein RIS-Dokument (Wurzel risdok fehlt).")
    nutzdaten = root.find(f"{NAMESPACE}nutzdaten")
    if nutzdaten is None or len(nutzdaten) != 1 or local(nutzdaten[0].tag) != "abschnitt":
        raise ValueError("Unerwartete Struktur der Nutzdaten.")
    abschnitt = nutzdaten[0]
    if abschnitt.get("nr") != "1":
        raise ValueError("Unerwartete Abschnittsnummer.")
    fields = {}
    for element in abschnitt.iter(f"{NAMESPACE}absatz"):
        key = element.get("ct")
        if key and element.get("typ") == "erltext" and key not in {"text", "beachte", "anmerkung"}:
            fields.setdefault(key, element_text(element))
    return {
        "version": root.get("h-version", ""),
        "fields": fields,
        "blocks": read_blocks(abschnitt),
    }


def norm_text(document):
    """Normtext eines Dokuments: Absätze, Aufzählungen, Fußnoten und Tabellen."""
    parts = []
    for block in document["blocks"]:
        if block.kind in {"absatz", "table", "schluss"}:
            if block.text:
                parts.append(block.text)
        elif block.kind == "liste":
            for item in block.items:
                if item.text:
                    parts.append(item.text)
    return normalized(" ".join(parts))


def structure(document):
    """Gliederungsüberschriften (Teil, Hauptstück, Abschnitt, Unterabschnitt) eines Dokuments."""
    return [block for block in document["blocks"] if block.kind == "heading" and block.typ in GLIEDERUNG]


def paragraph_heading(document):
    # Im Landesrecht steht die Paragraphenbezeichnung ("§ 14") als eigene Überschrift vor dem Titel.
    headings = [block.text for block in document["blocks"] if block.kind == "heading" and block.typ == "para"
                and not re.fullmatch(r"§ ?[0-9]+ ?[a-z]*\.?", block.text)]
    return normalized(headings[0]) if headings else ""


def note_count(document):
    return sum(1 for block in document["blocks"] if block.kind == "note")


def repealed(document):
    text = norm_text(document)
    return bool(re.search(r"\(Anm\.?: (?:[Aa]ufgehoben|entfallen)", text)) and len(text) < 600


def absaetze(document):
    """Absätze mit ihren Aufzählungspunkten: Liste aus (nummer, text, punkte).

    Die Nummer ist ``None`` für unnummerierte Absätze und ``"fn"`` für Fußnoten
    und Schlusstexte. Führt ein Dokument keine nummerierten Absätze, so sind
    seine Erläuterungstexte der Normtext.
    """
    blocks = document["blocks"]
    numbered = any(block.kind == "absatz" and block.typ in {"abs", "satz", "promkleinlsatz"} for block in blocks)
    result = []
    current = None
    for block in blocks:
        if block.kind == "absatz":
            text = re.sub(r"^§ [0-9]+[a-z]*\. ", "", normalized(block.text))
            if block.typ in {"abs", "satz", "promkleinlsatz"} or not numbered:
                match = re.match(r"^\((\d+[a-z]?)\) ", text)
                if match:
                    current = (match[1], text[match.end():], [])
                else:
                    current = (None, text, [])
                result.append(current)
            elif current is not None and re.match(r"^\((\d+[a-z]?)\) a\) ", "(" + str(current[0]) + ") " + current[1]) \
                    and re.match(r"^[b-z]\) ", text):
                # MRG § 29 Abs. 3 bis 2025: "(3) a) …" im Absatz, "b) …" als eigener Text danach.
                current[2].append(Item(0, text[:2], text[3:], text[3:]))
            else:
                current = ("fn", text, [])
                result.append(current)
        elif block.kind in {"liste", "table", "schluss"} and current is not None:
            if block.text:
                current[2].append(Item(0, "", block.text, block.text))
            for item in block.items:
                # MRG § 29: "(3) a)" steht als Listennummer; damit beginnt ein neuer Absatz.
                match = re.fullmatch(r"\((\d+[a-z]?)\) ([a-z0-9]+[.)])", item.symbol)
                if match:
                    current = (match[1], "", [])
                    result.append(current)
                    item = Item(item.level, match[2], item.text, item.raw)
                current[2].append(item)
    return result


def place(paragraph):
    """Fundstelle in der Schreibweise des RIS; Anlagen tragen kein Paragraphenzeichen."""
    return paragraph if paragraph.startswith("Anl. ") else f"§ {paragraph}"


def matches_excerpt(document, statement):
    """Prüfen, ob ein Quellausschnitt im bezeichneten Absatz, einer Ziffer oder einem Buchstaben steht.

    Ohne Ziffer muss der Ausschnitt im Absatztext oder in einem seiner Punkte
    stehen. Mit Ziffer wird der Punkt mit diesem Symbol gesucht; ein Buchstabe
    bezeichnet einen der folgenden Unterpunkte der nächsten Ebene.
    """
    excerpt = normalized(statement["excerpt"])
    wanted = statement.get("absatz")
    nummer = statement.get("nummer")
    buchstabe = statement.get("buchstabe")
    for number, text, items in absaetze(document):
        if wanted is not None and number != wanted:
            continue
        if wanted is None and number == "fn":
            continue  # Fußnoten nur bei ausdrücklicher Bezeichnung "fn"
        if nummer is None:
            if excerpt in text or any(excerpt in item.text for item in items):
                return True
            continue
        for index, item in enumerate(items):
            if item.level > 1 or item.symbol != f"{nummer}.":
                continue
            if buchstabe is None:
                if excerpt in item.text:
                    return True
                continue
            for child in items[index + 1:]:
                if child.level <= item.level:
                    break
                if child.symbol == f"{buchstabe})" and excerpt in child.text:
                    return True
    return False
