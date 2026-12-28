# Projekt-Review – Befunde & Aufgabenliste

Datum: 2026-12-22  
Geprüfter Stand: Commit `1a091e0` (`main`)  
Ausgangszustand: `bash scripts/verify.sh` läuft offline fehlerfrei durch (241 Theoreme im Axiomaudit, keine Compiler-Warnungen).

Diese Datei dokumentiert alle gefundenen Bugs, Härtungslücken, Dokumentations-Abweichungen und Wartungspunkte als konkrete Übergabe für die Weiterbearbeitung.

---

## Priorität 1: Bugs & Logikfehler

### F1. Kodierungs-Mismatch bei mehrbuchstabigen Suffixen (`References.lean` vs. `scripts/references.py`)
- **Dateien:**
  - `AustrianLegalLean/Statutes/References.lean` (Zeilen 36–51, 70–81)
  - `scripts/references.py` (Zeilen 182–187)
  - Indirekt: `scripts/fine_references.py` (importiert `key_number`)
- **Problem:**
  - `References.lean` kommentiert `suffixCode` mit *„erste Stelle am höchsten“*, implementiert aber **Little-Endian**:
    `suffixCode ['a', 'b'] = suffixCode ['b'] * 27 + 1 = 2 * 27 + 1 = 55`.
  - `scripts/references.py` implementiert `key_number` hingegen **Big-Endian**:
    `key_number("2ab")` ergibt `code = (0 * 27 + 1) * 27 + 2 = 29`.
  - Der Fehler schlägt aktuell nur deshalb nicht zu, weil keines der 15 archivierten Gesetze einen Paragraphen- oder `lit.`-Schlüssel mit zwei *verschiedenen* Buchstaben (z. B. `§ 12ab`) enthält (`aa` liefert zufällig in beiden Varianten `28`). Sobald ein solcher Schlüssel auftaucht, stimmen Suchbaum (`inForceTree` / `units`) und `keyOf` nicht mehr überein und `inForce_keys` / `dangling_exact` scheitern. Zudem kehrt Little-Endian die lexikographische Reihenfolge um (`"1ab" > "1ba"`).
- **Lösungsvorschlag:**
  - `suffixCode` in `References.lean` auf Big-Endian umstellen (per `foldl (fun acc c => acc * 27 + (c.toNat - 'a'.toNat + 1)) 0`), sodass Kommentar, Lean-Code und Python-Skript übereinstimmen.
  - `lettersAux` (Zeile 70) entsprechend anpassen (Zeichenfolge beim Dekodieren umkehren, sodass `nameOf (keyOf "2ab") == "2ab"` weiter gilt).
  - `suffixCode_examples` und `keyOf_examples` (Zeilen 46–51) auf `29` aktualisieren; `#guard`-Checks für `"1ab"`, `"1ba"` und die Ordnung `keyOf "1ab" < keyOf "1ba"` ergänzen.
  - Optional: kleine Selbstprüfung in `scripts/references.py`, die Python- und Lean-Kodierung an `"2ab"` abgleicht.

### F2. Irrelevante Gründe in `BVergG2018.openReason`
- **Datei:** `AustrianLegalLean/Statutes/BVergG2018/Cases.lean` (Zeilen 138–153)
- **Problem:** `openReason` hängt `"Auftraggeberkategorie nach Anhang III ungeklärt"` / `"strittig"` bedingungslos an, sobald `c.listedInAnnexIII` nicht geklärt ist – auch dann, wenn `c.kind == .works` oder (`c.kind == .services && c.socialServices == .yes`). In beiden Fällen hat `listedInAnnexIII` keinerlei Einfluss auf `candidateThresholds`. Bei einem Fall mit offenem Wertintervall (z. B. Bauauftrag mit `listedInAnnexIII := .unknown`, Wert `5 300 000` bis `5 500 000`) wird eine irrelevante Tatsache als Offenheitsgrund gemeldet.
- **Lösungsvorschlag:**
  - `listedInAnnexIII` in `openReason` nur dann als Grund nennen, wenn die Kategorie tatsächlich relevant ist (`c.kind == .supplies || (c.kind == .services && c.socialServices != .yes)` – bzw. idealerweise analog zu `MRG.openFacts` in `AustrianLegalLean/Statutes/MRG/Lease.lean` prüfen, ob das Festlegen der Tatsache das Ergebnis überhaupt ändert).
  - Test/Gegenbeispiel ergänzen (z. B. `#guard` oder Fall).

### F3. Zu lasche Prüfungen in `Inventory.lean` (`isoDate` und `digitsValue`)
- **Datei:** `AustrianLegalLean/Statutes/Inventory.lean` (Zeilen 79–83, 168–170, 189–198)
- **Problem:**
  1. `isoDate` prüft für Monat und Tag nur Ziffern und `e == '0' || e == '1'`. Ungültige Kalenderdaten wie `2026-19-99` oder `2026-00-00` werden akzeptiert.
  2. `digitsValue` dokumentiert *„Wert einer Ziffernfolge ohne führende Null und mit mindestens einer Ziffer“*, weist führende Nullen aber nicht zurück (`digitsValue ['0', '1'] = some 1`). Dadurch akzeptieren `articleNumber`, `provisionLabel` und `annexNumber` führende Nullen (z. B. `"Anl. 01"`), anders als `paragraphKey`.
  3. `provisionLabel` verwendet `(splitChars '/' key.toList).getLast!` (partieller Zugriff mit `!`; funktioniert zwar, weil `splitChars` nie leer ist, ist aber unnötig unsicher).
- **Lösungsvorschlag:**
  1. `isoDate` über `Core.Date.calendar` (oder eine explizite Monats-/Tagesprüfung) absichern und Gegenproben (`2026-19-99`, `2026-02-29`) als `#guard` aufnehmen.
  2. In `digitsValue` führende Nullen ablehnen (`match digits with | [] | '0' :: _ => none | ...`). Achtung: prüfen, ob `digitsValue` irgendwo für `"0"` gebraucht wird (`keyOf` in `References.lean` nutzt `digitsValue` für Paragraphenstämme ≥ 1 und fällt mit `.getD 0` auf `0` zurück; für `Stelle.code` bei leerem String liefert `digitsValue [] = none → 0`, das bleibt kompatibel, sollte aber per `verify.sh` getestet werden).
  3. `.getLast!` durch `.getLast?` ersetzen.

### F4. Doppeltes `"Euro Euro"` bei Losfällen auf `belege.html`
- **Datei:** `scripts/render_site.py` (Zeile 949–953, speziell Zeile 952)
- **Problem:** `candidate['text']` aus `Report.lean` enthält bereits `" Euro"` (z. B. `"5 404 000 Euro"`). `render_site.py` hängt nochmals `" Euro"` an:
  ```python
  f"Schwellenwert {' / '.join(candidate['text'] for candidate in case['candidates'])} Euro"
  ```
  Ergebnis im ausgelieferten HTML (`docs/site/belege.html`): `Schwellenwert 5 404 000 Euro Euro`.
- **Lösungsvorschlag:** Das zusätzliche ` Euro` am Ende des Format-Strings entfernen.

### F5. Geschütztes Leerzeichen frisst Komma in `render_site.py`-Logzeile
- **Datei:** `scripts/render_site.py` (Zeile 1343)
- **Problem:**
  ```python
  print(f"Startseite, Belege und {len(pages)} Dokumentationsseiten: {total:,} Bytes".replace(",", "\u00a0"))
  ```
  `.replace(",", "\u00a0")` ersetzt auch das Komma hinter `"Startseite"` → `"Startseite\u00a0 Belege und 7 Dokumentationsseiten: ..."`.
- **Lösungsvorschlag:** `euro(total)` verwenden oder `.replace` nur auf `f"{total:,}"` anwenden.

### F6. Fehlender Navigationslink `#befristung` auf `belege.html`
- **Datei:** `scripts/render_site.py` (Zeilen 1263–1268)
- **Problem:** Die Sektion `<h2 id="befristung">Mietrecht: Mindestbefristung</h2>` existiert auf `belege.html`, fehlt aber in `evidence_nav`.
- **Lösungsvorschlag:** `<a href="#befristung">Mietrecht</a>` (oder `Mindestbefristung`) nach `<a href="#lose">Lose</a>` in `evidence_nav` ergänzen.

### F7. Hardcodierte `Bundesnormen`-URLs in `render_site.py`
- **Datei:** `scripts/render_site.py` (Zeile 690–710 `history_table`, Zeile 754–774 `calculator_sources`)
- **Problem:** RIS-Links werden fest als `https://www.ris.bka.gv.at/Dokumente/Bundesnormen/{id}/{id}.html` zusammengesetzt. Für Bundesrecht stimmt das, für Landesrecht (Bauordnungen) würde es tote Links erzeugen.
- **Lösungsvorschlag:** `record["dokumentUrl"]` aus `capture.json` verwenden (wie bereits in `scripts/write_results.py` Zeile 77) oder anhand von `bundesland` die jeweilige RIS-URL auflösen.

### F8. Randfälle in `scripts/rechner.js` (`betrag` bei Cent-Spannen und `wann` bei `disputed`)
- **Datei:** `scripts/rechner.js` (Zeilen 32–37, 77–83)
- **Problem:**
  1. `betrag()` schneidet Cent ab (`"139 999,99"` → `139999`, `"139 999,50"` → `139999`). Für den Vergleich gegen ganzzahlige Schwellenwerte ist das korrekt (`⌊x⌋ ≥ T ⇔ x ≥ T`), aber für eine invertierte Spanne innerhalb desselben Euro (`low = 139 999,99`, `high = 139 999,50`) greift die Prüfung `low > high` nicht mehr.
  2. `wann()` prüft `fall.annexIII === "unknown"`. Im HTML-Formular existiert aktuell zwar kein `"disputed"`, aber `bewerte()` unterstützt `"disputed"` – würde es jemals übergeben, gäbe `wann()` nur `"wenn "` zurück.
- **Lösungsvorschlag:**
  1. Entweder in Cent rechnen (`Math.round` / String-Parsing auf ganze Cent) oder den Vergleich `low > high` vor dem Abschneiden der Cent (in Cent) durchführen, und einen entsprechenden Testfall in `scripts/check_rechner.js` aufnehmen.
  2. In `wann()` `fall.annexIII !== "yes" && fall.annexIII !== "no"` prüfen (analog zu `annexXVI`).
  3. In `bewerte()` defensiv `fall.low >= 0` prüfen (falls als Modul extern verwendet).

---

## Priorität 2: Verifikationspipeline & Reproduzierbarkeit

### F9. Lücken im Regex für verbotene Konstrukte (`scripts/verify.sh`)
- **Datei:** `scripts/verify.sh` (Zeilen 21–24)
- **Problem:**
  - `AustrianLegalLean.lean` im Root wird nicht mitgeprüft (nur `AustrianLegalLean` und `Main.lean`).
  - `^[[:space:]]*axiom[[:space:]]` und `^[[:space:]]*(unsafe|partial)[[:space:]]+def` erfassen keine Varianten mit Modifizierern wie `private axiom`, `protected axiom`, `private partial def`, `noncomputable partial def`, `unsafe inductive`, `unsafe structure`, `unsafe opaque` oder `@[inline, extern ...]`.
- **Lösungsvorschlag:** `AustrianLegalLean.lean` in die Dateiliste aufnehmen und das Muster härten, z. B. auf Schlüsselwörter nach beliebigen Modifizierern (`\b(axiom|unsafe|partial)\b` auf Code-Zeilen bzw. `@\[[^]]*\bextern\b` und `implemented_by`). Achtung: Kommentare/Strings (z. B. Docstrings, die das Wort „axiom“ oder „partial“ erwähnen) beachten oder gezielt Deklarationszeilen matchen.

### F10. Zu breiter Fehlercheck im Axiomaudit (`scripts/verify.sh`)
- **Datei:** `scripts/verify.sh` (Zeile 37)
- **Problem:** `if "error" in log:` schlägt fehl, sobald irgendwann ein Theorem- oder Bezeichnername die Zeichenkette `"error"` enthält.
- **Lösungsvorschlag:** Gezielt nach Lean-Fehlermeldungen prüfen (z. B. `re.search(r":\d+:\d+: error:", log)` oder Zeilenbeginn `error:`).

### F11. Nicht-atomare Berichts-Schreibvorgänge während `verify.sh`
- **Dateien:** `scripts/verify.sh`, `scripts/references.py`, `scripts/fine_references.py`, `scripts/check_dates.py`, `scripts/fremdbefunde.py`
- **Problem:** Während `demo.json`, `demo.md` und `axioms.txt` sauber in `$scratch_dir` erzeugt und erst nach bestandener Prüfung nach `reports/` verschoben werden, überschreiben `references.py`, `fine_references.py`, `check_dates.py` und `fremdbefunde.py` ihre Dateien in `reports/` direkt mitten im Lauf – auch wenn ein späterer Schritt fehlschlägt.
- **Lösungsvorschlag:** Optional Ausgabepfad als CLI-Argument übergeben, in `$scratch_dir` schreiben und am Ende von `verify.sh` gemeinsam nach `reports/` verschieben.

### F12. Nicht-deterministisches Erzeugungsdatum in `docs/site/`
- **Datei:** `scripts/render_site.py` (Zeile 1338)
- **Problem:** `render(..., date.today().isoformat())` schreibt das aktuelle Tagesdatum in den Footer von `docs/site/index.html` und `docs/site/belege.html`. Jeder Lauf von `bash scripts/verify.sh` an einem anderen Tag erzeugt dadurch einen Git-Diff in beiden HTML-Dateien, obwohl sich nichts geändert hat.
- **Lösungsvorschlag:** Entweder das Datum aus dem Rechtsstand (`demo["source"]["fassungVom"]`) / letzten Git-Commit-Datum beziehen oder ein optionales `--date`-Flag anbieten, damit wiederholte Offline-Läufe bit-identische Artefakte erzeugen.

### F13. Zeitzonen-Inkonsequenz beim Standard-Stichtag in `scripts/fetch_sources.py`
- **Datei:** `scripts/fetch_sources.py` (Zeile 662)
- **Problem:** `check_hours` verwendet `ZoneInfo("Europe/Vienna")`, `refresh` nutzt als Default für `--stichtag` jedoch `datetime.now(timezone.utc).date().isoformat()`. Zwischen 00:00 und 02:00 Uhr Wiener Zeit wird dadurch der Vortag abgerufen.
- **Lösungsvorschlag:** `datetime.now(ZoneInfo("Europe/Vienna")).date().isoformat()` verwenden.

---

## Priorität 3: Dokumentations- & Metadaten-Drift (nach dem Ausbau am 21.12.2026)

Durch die Aufnahme von MRG (§§ 29, 49k) und den übrigen Bauordnungen sind mehrere Zahlen und Umfangsangaben veraltet:

| Datei | Stelle | Veralteter Stand | Aktueller Stand |
|---|---|---|---|
| `scripts/write_results.py` (Z. 107) & `formalisation.json` (Z. 136) | `levels_note` | `"rules: BVergG 2018 §§ 12-16 only"` | `BVergG 2018 §§ 12–16` **und** `MRG §§ 29, 49k` |
| `README.md` (Z. 43) | Abschnitt „Stand“ | „Inhaltlich bearbeitet sind die §§ 12 bis 16 BVergG 2018, fünf von 382 Paragraphen.“ | MRG §§ 29, 49k mitnennen (steht in der Tabelle darunter bereits) |
| `STATUS.md` (Z. 17) | Abschnitt „Aussagen und Regelbindung“ | „77 Aussagen sind im Manifest verzeichnet …“ | 88 Aussagen (inkl. 11 Aussagen zu §§ 29 und 49k MRG) |
| `STATUS.md` (Z. 29) | Abschnitt „Befunde“ | „17 von 2.445 inneren Verweisen“ | 17 von 2.839 inneren Verweisen (inkl. 394 im MRG) |
| `docs/lean-nachweise.md` (Z. 25, 47–48) | „Was wir richtig machen“ & Vergleichstabelle | „Alle 139 Sätze“, „11 Gesetze strukturell“, „14 Einträge“ | 241 Sätze, 15 Gesetze strukturell, 18 Einträge |
| `docs/quellen.md` (Z. 88) | „Vom XML zum Quellausschnitt“ | „Alle 3.623 archivierten Dokumente werden gelesen.“ | 6.722 archivierte Dokumente |
| `docs/methodik.md` (Z. 193) | Abschnitt 9 „Vergleich“ | „wir bearbeiten fünf Paragraphen inhaltlich“ | §§ 12–16 BVergG 2018 + §§ 29, 49k MRG (bzw. 6/7 Paragraphen) |
| `scripts/render_site.py` (Z. 921) | Vergleichstabelle | `"6 Paragraphen inhaltlich"` | Konsistent mit `methodik.md` / `lean-nachweise.md` halten (6 vs. 7 inkl. § 49k klären) |

---

## Priorität 4: Wartbarkeit, Hygiene & offene Projektrisiken

### F14. Ungenutzter Code & leere Verzeichnisse
- `AustrianLegalLean/Core.lean`: `abbrev Tick := Nat` (Z. 13), `Date.lt` (Z. 35) und `Interval.member` (Z. 101) werden nirgends verwendet → entweder entfernen oder gezielt nutzen/testen.
- Leere Verzeichnisse `AustrianLegalLean/Examples` und `AustrianLegalLean/Statutes/ABGB` entfernen (oder bei Bedarf erst anlegen, wenn Inhalt entsteht).

### F15. CLI-Lücke in `Main.lean`
- `Main.lean` unterstützt `--case FALL-ID` und `--los LOSFALL-ID`, aber keinen Schalter (z. B. `--miete FALL-ID [--json]`) für einzelne MRG-Fälle, obwohl der Standardlauf `MRG.leaseCases` mit ausgibt.

### F16. `LotCase` trennt Liefer- und Dienstleistungsaufträge nicht
- In `AustrianLegalLean/Statutes/BVergG2018/LotCases.lean` (Z. 14–22) unterscheidet `LotCase` nur `works : Bool` statt `kind : ContractKind`.
- Folge in `AustrianLegalLean/Analysis/Report.lean` (Z. 204–215): `lotCandidateSources` zitiert bei `works = false` und `socialServices = .no` gleichzeitig die Aussagen aus § 15 (Lieferaufträge) **und** § 16 (Dienstleistungsaufträge). Außerdem fehlt bei `lotCaseJson` (Z. 241) das `.eraseDups`, das `caseJson` auf `sources` anwendet.

### F17. Modularisierung von `scripts/render_site.py`
- `scripts/render_site.py` umfasst 1.348 Zeilen (CSS, Markdown-Parser, SVG-Charts, Rechner-Einbindung, alle HTML-Seiten in einer Datei). Bei weiterem Ausbau (englische Kurzfassung, weitere Gesetze) empfiehlt sich eine Trennung in CSS/Templates, Markdown-Renderer und Seitenlogik.

### F18. `.gitignore`-Absicherung für `entwuerfe/`
- `entwuerfe/` (enthält u. a. `throway-ordner.json` mit einem `write_token`) ist derzeit nur lokal in `.git/info/exclude` ignoriert, nicht in `.gitignore`. Ein Eintrag in `.gitignore` schützt zuverlässiger davor, Entwürfe oder lokale Tokens auf einem anderen Clone versehentlich zu committen.

### F19. Offene strategische Punkte (bereits im Projekt dokumentiert)
1. **Lizenzklärung (`NOTICE`):** Die aus `lean4germanlaw` übernommenen Teile in `Inventory.lean`, `Report.lean`, `fetch_sources.py`, `normset_inventory.py`, `statements.py` und `verify.sh` haben mangels Lizenzdatei dort noch keine belastbare Lizenz.
2. **Juristische Durchsicht (`docs/review-bogen.md`):** L1–L16 durch eine zweite Person fachjuristisch prüfen lassen – insbesondere L3 (rückwirkende Anwendung BGBl. II Nr. 214/2026), L6 (20-%-Grenze bei Losen) und L16 (gesetzliche Erneuerung alter Mietverträge ab 1.1.2026).

---

## Abschlussprüfung nach Umsetzung

Nach Behebung der Punkte (v. a. F1–F13):
```bash
export PATH="$HOME/.elan/bin:$PATH"
bash scripts/verify.sh
git status -s
git diff --stat
```
Prüfen, dass:
1. `verify.sh` vollständig grün durchläuft (inkl. aller Axiome, Gegenproben, Rechner-Prüffälle und `write_results.py`),
2. `formalisation.json`, `reports/` und `docs/site/` konsistent aktualisiert sind,
3. kein `"Euro Euro"` mehr in `docs/site/belege.html` vorkommt.
