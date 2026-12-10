# Beobachten

Quellen und Projekte, die für die Weiterarbeit relevant sind. Stand der Beobachtung: 10. Dezember 2026.

## offenesrecht.at

- Adresse: <https://offenesrecht.at> · API-Beschreibung: <https://offenesrecht.at/api/v1/openapi.json>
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
- Bezug zu diesem Projekt: methodischer Vergleich, wie Quellen, Stichtage und Beweise verknüpft werden. Für Rechtsprechung im Vergaberecht (VwGH, BVwG) zeigt es, dass RIS-Entscheidungstexte je Entscheidung maschinenlesbar abrufbar sind; eigene Quelle bliebe ein eigener RIS-Abruf. Zu klären: Lizenz, ob das BVergG 2018 in `austria-law` enthalten ist, und die Aktualität.
