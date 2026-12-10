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
