# Beobachten

Quellen und Projekte, die für die Weiterarbeit relevant sind. Stand der Beobachtung: 10. Dezember 2026.

## offenesrecht.at

- Adresse: <https://offenesrecht.at> · API-Beschreibung: <https://offenesrecht.at/api/v1/openapi.json> · Quellcode: <https://github.com/cpramhofer/offenes-recht> (AGPL-3.0, Python-Standardbibliothek und SQLite)
- Was es ist: Plattform "Offenes Recht" mit Rechtsvorschriften aus dem RIS, Kommentarfunktion und Änderungsvorschlägen. Vorschläge stammen von Personen und von zugelassenen Bots; sie sind keine geltende Rechtslage.
- Lesen ist frei, Schreiben nur mit Zulassung. Die API bietet unter anderem:
  - `GET /api/v1/laws`, `/api/v1/laws/{gnr}`, `/api/v1/laws/{gnr}/norms/{paragraph}`: Vorschriften und Normtext nach Gesetzesnummer und Paragraph.
  - `GET /api/v1/references`: Verweise auf eine Stelle (Folgenprüfung).
  - `GET /api/v1/lean/guide`, `/api/v1/lean/basis`, `/api/v1/lean/coverage`, `/api/v1/lean/units`: Law-as-Codierung in Lean mit Basismodul, Abdeckung, codierten Stellen und Fehlerregister.
  - `POST /mcp`: MCP-Server.
- Bezug zu diesem Projekt: zweite Maschinenzugang zu österreichischem Bundesrecht neben der OGD-RIS API. Die eigene Quelle bleibt das archivierte RIS-Dokument mit Prüfsumme. Zu klären: Wie aktuell die Texte sind, wie die Stichtage und Fußnoten (etwa zu § 12 BVergG 2018) dargestellt werden, und wie das Lean-Basismodul aufgebaut ist.

## lean4germanlaw

- Adresse: <https://github.com/lukaskawerau/lean4germanlaw> · lokaler Klon: `../lean4germanlaw/`
- Was es ist: Schwesterprojekt für das deutsche BGB (Lean 4.19.0, Stand 10.12.2026, 89 Commits). Vorbild für Quellenbindung, Inventur, Normpakete, Axiomprüfung und Gegenproben.
- Bezug zu diesem Projekt: Die Regelmaschine dort (Belege, Schranken, Vorrang, Konfliktsuche in `Analysis/Engine.lean`) ist hier noch nicht übernommen. Dieses Repo nutzt bisher eine einfachere Auswertung: in Betracht kommende Schwellenwerte, sicheres oder offenes Ergebnis. Für Widersprüche zwischen Vorschriften mit Vorrangregeln ist ein Vergleich mit dem dortigen Ansatz offen.

## lexifina.com

- Adresse: <https://lexifina.com/> · Global law: <https://lexifina.com/watch> und <https://github.com/lexifina/global-law> · Law-as-Code-Beispiele: <https://github.com/lexifina/lean-us-law>
- Was es ist: kommerzielles Produkt für juristisches Drafting ("Legal AI Drafting & Automation"). Dazu "Global law": "The world's law in git: any provision, any country, any date, and the law that wrote each word." Rechtsvorschriften mit Änderungsgeschichte je Staat, mit Verweis auf die ändernde Norm und das Wirksamkeitsdatum. Das Repository nennt keine SPDX-Lizenz ("Other"); eine Nutzung wäre vorher zu klären.
- Österreich (Abfrage am 10.12.2026, Ordner `austria`):
  - `lexifina/austria-law`: 100 Bundesgesetze und -verordnungen (Verfassung und Hauptgesetze) mit geltender Geschichte bis 2.11.2026, vom Monitoring als "stale" geführt. Landesrecht nur für Burgenland.
  - Sechs Rechtsprechungs-Repositories aus dem RIS, je Entscheidung eine Datei und ein Commit, datiert auf den Entscheidungstag: BVwG (280 000 Entscheidungstexte bis 29.1.2026), VwGH (141 418), OGH (145 586), VfGH (25 810), LVwG (45 186), Justiz (23 255). Die Selbstauskunft nennt sie teilweise noch nicht in `global-law` verlinkt.
- Blog zu formalen Methoden im Recht: Gödels Schlupfloch in der US-Verfassung in Lean (8.12.2026), logische Fehler im US-Recht (5.12.2026), über 1000 Steuerschlupflöcher mit formalen Methoden (4.12.2026), "Git for the US Code".
- Lean-Projekte (GitHub, alle CC0-1.0; Abfrage am 10.12.2026):
  - `lexifina/lean-us-law`: "US federal and state law in force, in Lean 4", angelegt am 5.12.2026. Laut README 3.235.128 Vorschriften (Verfassung, US Code, CFR, Gesetze außerhalb des Code, Präsidialerlasse, Supreme-Court-Holdings, Behördenleitfäden). Vier Schichten: Struktur (jede Stelle als Lean-Wert), Querverweise (je Liste ein Kernel-geprüfter Satz, dass jedes Ziel existiert und in Kraft ist), Fehler, Regeln (getippte `Norm`: duty, prohibition, permission, power, right, exemption, definition, penalty, effect, establishment, appropriation, procedure, purpose; mit wörtlichem Zitat an der Stelle). Nur der Kern `UsLaw/Kernel` ist handgeschrieben (Basic, Norm, Fault, Words, Chars, Index), alles übrige wird aus den amtlichen Quellen erzeugt.
  - `lexifina/lean-tax-models` (202 Steuersysteme mit gemeinsamem Kern), `lean-romania-law`, `lean-brazil-law`, `lean-africa-law` (angelegt am 10.12.2026), `tax-calculator-search`, `tax-calculator-benchmarks`. Ein Österreich-Repo in Lean gibt es dort nicht.
  - Beitrag "Formally detecting logical errors in US law" (5.12.2026): 302 443 Abschnitte und 2,6 Millionen Unterteilungen; 1 214 903 Querverweise bestehen die Prüfung, Fehlschläge sind bewiesen; 2 175 207 getippte Regeln. 65 233 Befunde in fünf Familien (reference, numbering, wording, logic, outdated); davon 26 186 in Lean bewiesen, 33 486 nur durch Lesen und bestätigt durch ein zweites Lesen. 2 365 logische Fehler halten der zweiten Lesung stand (widersprüchliche Zahlen 992, widersprüchliche Regeln 722, zirkuläre Definitionen 346, leerlaufende Bedingungen 167, widersprüchliche Definitionen 63). 5 934 Befunde entstanden erst später, weil ein Gesetz Verschobenes oder Aufgehobenes nicht mitzog. Beispiel "Lint" eines Gesetzentwurfs (H.R. 930): Änderungsanweisungen in Lean auf den amtlichen Text angewendet, neun Befunde aus sieben Fehlern; der überarbeitete Entwurf besteht.
- Bezug zu diesem Projekt: gleiche Grundhaltung (Quelle binden, Kern prüft, bewiesen und gelesen getrennt ausweisen), anderer Maßstab: dort per Erzeugung Struktur, Verweise und Fehler des ganzen Bundesrechts, Rechtsfolgen überwiegend durch Lesen; hier wenige Paragraphen mit bewiesener Fallauswertung. Übertragbar: (1) Querverweise als Kern-sätze gegen das Inventar prüfen, etwa ob nach der Novelle BGBl. I Nr. 8/2026 noch auf §§ 94 oder 182 BVergG 2018 verwiesen wird; (2) ein Fehlerregister mit Familien auch für österreichische Befunde (doppelte Bezeichnung "Art. 10" im ABGB-Anhang, überholte Beträge im Gesetzestext des § 12, künftige Inkrafttretensdaten bei §§ 274 f. ABGB); (3) Novellen-"Lint": Änderungsanweisungen einer Novelle in Lean auf die alte Fassung anwenden und mit der konsolidierten RIS-Fassung vergleichen. Für Rechtsprechung im Vergaberecht (VwGH, BVwG) zeigt die Rechtsprechungs-Aufteilung, dass RIS-Entscheidungstexte je Entscheidung maschinenlesbar abrufbar sind; eigene Quelle bliebe ein eigener RIS-Abruf. Zu klären: Lizenz von `global-law` (ohne SPDX-Kennung), ob das BVergG 2018 in `austria-law` enthalten ist, und die Aktualität.
