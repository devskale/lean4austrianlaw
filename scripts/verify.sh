#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
if [[ "${1:-}" == "--clean" ]]; then
  lake clean
elif [[ "$#" != 0 ]]; then
  printf '%s\n' 'Verwendung: bash scripts/verify.sh [--clean]' >&2
  exit 2
fi

lean --version
lake --version
mkdir -p reports
lake build 2>&1 | tee reports/build.txt | grep -v "^info:" || test "${PIPESTATUS[0]}" -eq 0
scratch_dir="$(mktemp -d reports/.verify.XXXXXX)"
# Alle Berichte entstehen hier und kommen erst nach bestandener Prüfung gemeinsam nach reports/.
staged="$scratch_dir/reports"
mkdir "$staged"
trap 'rm -rf -- "$scratch_dir"' EXIT

# Die Prüfungen hängen nur vom Build ab und laufen gleichzeitig. `pruefe` startet eine Funktion im
# Hintergrund, `abwarten` gibt die Ausgaben der Reihe nach aus und bricht ab, wenn eine Prüfung scheitert.
names=()
pids=()
mkdir "$scratch_dir/log"
pruefe() {
  ( set -e; "$1" ) > "$scratch_dir/log/$1" 2>&1 &
  names+=("$1")
  pids+=("$!")
}
abwarten() {
  local i failed=""
  for i in "${!pids[@]}"; do
    wait "${pids[$i]}" || failed="$failed ${names[$i]}"
    cat "$scratch_dir/log/${names[$i]}"
  done
  if [[ -n "$failed" ]]; then
    printf 'Nicht bestanden:%s\n' "$failed" >&2
    exit 1
  fi
}

# Keine verbotenen Konstrukte: sie könnten den Kernel-Aussagen die Basis entziehen oder das
# kompilierte Programm vom bewiesenen Term trennen.
# Die Wörter sind überall gesperrt, auch in Kommentaren: So gibt es keine Lücke durch Modifizierer wie `private`.
if grep -rnE '\b(sorry|native_decide|axiom|implemented_by|extern|unsafe[A-Za-z]*|partial|run_cmd|run_meta|run_elab|skipKernelTC)\b|#eval|#reduce' \
    --include='*.lean' AustrianLegalLean AustrianLegalLean.lean Main.lean; then
  printf '%s\n' 'Verbotenes Konstrukt in einer Lean-Datei.' >&2
  exit 1
fi
printf '%s\n' 'Kein sorry, native_decide, axiom, implemented_by, extern, unsafe, partial oder #eval in den Lean-Dateien.'

# Axiomprüfung: jeder im Regelkatalog verzeichnete Nachweis genau einmal, nur Standardaxiome.
lake exe legal-demo --json > "$scratch_dir/demo.json"
axiome() {
lake env lean AustrianLegalLean/Verification/Trust.lean > "$scratch_dir/axioms.txt" 2>&1 || { cat "$scratch_dir/axioms.txt"; exit 1; }
python3 - "$scratch_dir/axioms.txt" "$scratch_dir/demo.json" <<'PY'
from pathlib import Path
import json, re, sys

log = Path(sys.argv[1]).read_text()
demo = json.loads(Path(sys.argv[2]).read_text())
if re.search(r"^(?:.*:\d+:\d+: )?error\b", log, re.M):
    raise SystemExit("Das Axiomaudit enthält Fehler.")
names = set(re.findall(r"'([^']+)' (?:does not depend on any axioms|depends on axioms:)", log))
expected = {name for rule in demo["rules"] for name in rule["theorems"]}
audit = set(re.findall(r"^#print axioms (\S+)$", Path("AustrianLegalLean/Verification/Trust.lean").read_text(), re.M))
def known(name):
    return any(listed == name or listed.endswith("." + name) for listed in names)

if len(names) != len(audit) or not all(known(name) for name in audit):
    raise SystemExit("Das Axiomaudit enthält nicht alle vorgesehenen Theoreme.")
if not all(known(name) for name in expected):
    raise SystemExit(f"Regelkatalog verweist auf nicht geprüfte Theoreme: {sorted(n for n in expected if not known(n))}")
allowed = {"propext", "Quot.sound", "Classical.choice"}
for axioms in re.findall(r"depends on axioms: \[([^\]]*)\]", log):
    unexpected = {a.strip() for a in axioms.split(",")} - allowed
    if unexpected:
        raise SystemExit(f"Unzulässige Axiomabhängigkeit: {unexpected}")
for finding in demo.get("findings", []):
    if finding["basis"] not in ("proved", "mechanical", "reading"):
        raise SystemExit(f"Befund {finding['id']}: unbekannte Grundlage")
    if finding["basis"] == "proved" and not finding["theorems"]:
        raise SystemExit(f"Befund {finding['id']}: 'proved' verlangt Sätze")
    missing = [name for name in finding["theorems"] if not known(name)]
    if missing:
        raise SystemExit(f"Befund {finding['id']} nennt nicht geprüfte Sätze: {missing}")
print(f"Axiomprüfung: {len(names)} Theoreme, davon {len(expected)} im Regelkatalog")
print(f"Befunde: {len(demo.get('findings', []))}, genannte Sätze stehen im Axiomaudit")
PY
}
pruefe axiome

# Quellen, Aussagen, Regel- und Fallbezüge sowie die Schwellenwert-Tabelle.
quellen() {
python3 scripts/fetch_sources.py verify --demo "$scratch_dir/demo.json"
}
pruefe quellen

# Gesetzestext neben den Lean-Definitionen und im Review-Bogen stimmt mit dem Manifest überein.
wortlaut() {
python3 scripts/check_wortlaut.py
}
pruefe wortlaut

# Gegenprobe: Tabelle, Fälle und Lose unabhängig von Lean aus dem Manifest nachgerechnet.
gegenprobe() {
python3 scripts/gegenprobe.py "$scratch_dir/demo.json"
}
pruefe gegenprobe

# Eingabe beliebiger Tatsachen: Zufallsfälle gegen die Gegenprobe, fehlerhafte Eingaben.
eingabe() {
python3 scripts/check_eingabe.py .lake/build/bin/legal-demo "$scratch_dir/demo.json"
}
pruefe eingabe
fristeingabe() {
python3 scripts/check_fristeingabe.py .lake/build/bin/legal-demo "$scratch_dir/demo.json"
}
pruefe fristeingabe

# Fristenden für jeden Tag von 2018 bis 2040 und die Fristfälle, in Python nachgerechnet.
fristen() {
python3 scripts/check_fristen.py .lake/build/bin/legal-demo "$scratch_dir/demo.json"
}
pruefe fristen

# Inventare aller Normenstände in Lean.
inventare() {
bash scripts/check_normsets.sh "$staged"
}
pruefe inventare

# Erzeugte Querverweis-Dateien stimmen mit dem Archiv überein (Skript läuft am Quellenarchiv).
querverweise() {
for generated in AustrianLegalLean/Statutes/Generated/*References.lean; do
    source_id="$(sed -n 's/^ERZEUGT durch scripts\/references.py aus \([^ ]*\) .*/\1/p' "$generated")"
    if [[ -z "$source_id" ]]; then
        printf 'Keine Quellen-ID in %s\n' "$generated" >&2
        exit 1
    fi
    python3 scripts/references.py "$source_id" "$scratch_dir/$(basename "$generated")" --reports "$staged"
    if ! cmp -s "$generated" "$scratch_dir/$(basename "$generated")"; then
        printf '%s\n' "Erzeugte Datei veraltet: $generated (python3 scripts/references.py $source_id $generated)" >&2
        exit 1
    fi
done
printf '%s\n' "Querverweis-Dateien: mit dem Quellenarchiv im Einklang."
}
pruefe querverweise

# Querverweise auf Absatz-, Ziffern- und Buchstabenebene, mit Gegenprobe an den fremden Befunden.
feine_verweise() {
mkdir "$scratch_dir/fine"
python3 scripts/fine_references.py "$scratch_dir/fine" --reports "$staged"
for generated in AustrianLegalLean/Statutes/Generated/*Fine.lean; do
    if ! cmp -s "$generated" "$scratch_dir/fine/$(basename "$generated")"; then
        printf '%s\n' "Erzeugte Datei veraltet: $generated (python3 scripts/fine_references.py AustrianLegalLean/Statutes/Generated)" >&2
        exit 1
    fi
done
}
pruefe feine_verweise

# Kalenderdaten: erzeugte Lean-Datei stimmt mit dem Archiv überein.
kalenderdaten() {
python3 scripts/check_dates.py "$scratch_dir/Dates.lean" --reports "$staged"
if ! cmp -s AustrianLegalLean/Statutes/Generated/Dates.lean "$scratch_dir/Dates.lean"; then
    printf '%s\n' 'Erzeugte Datei veraltet: python3 scripts/check_dates.py AustrianLegalLean/Statutes/Generated/Dates.lean' >&2
    exit 1
fi
}
pruefe kalenderdaten

# Rechner der Website: Beträge und Fristen aus Lean, Vergleich in JavaScript gegen Lean geprüft.
rechner() {
lake exe legal-demo --rechner > "$scratch_dir/rechner.json"
node scripts/check_rechner.js "$scratch_dir/rechner.json"
lake exe legal-demo --mietrechner > "$scratch_dir/mietrechner.json"
node scripts/check_mietrechner.js "$scratch_dir/mietrechner.json"
# Regeltabelle zum Datum von Eignungsnachweisen für andere Programme.
lake exe legal-demo --nachweisregeln | python3 -m json.tool --no-ensure-ascii --indent 1 > "$staged/nachweisregeln.json"
# Regeltabelle zu Stillhaltefrist, Zuschlag und Antragsfristen.
lake exe legal-demo --fristregeln | python3 -m json.tool --no-ensure-ascii --indent 1 > "$staged/fristregeln.json"

# Regeltabelle zu Signatur und Unterschrift.
lake exe legal-demo --signaturregeln | python3 -m json.tool --no-ensure-ascii --indent 1 > "$staged/signaturregeln.json"
# Strittige Punkte der Eignungsprüfung.
lake exe legal-demo --eignungsregeln | python3 -m json.tool --no-ensure-ascii --indent 1 > "$staged/eignungsregeln.json"
python3 - "$staged" "$scratch_dir/rechner.json" "$scratch_dir/mietrechner.json" <<'PY'
from pathlib import Path
import json, sys

for path in map(Path, sys.argv[2:]):
    report = json.loads(path.read_text())
    data = {**report["data"], "checkedProbes": len(report["probes"])}
    Path(sys.argv[1], path.name).write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")
PY
}
pruefe rechner

# Verweisbefunde aus austrian-law-lean am eigenen RIS-Abruf nachgerechnet.
fremdbefunde() {
python3 scripts/fremdbefunde.py check --reports "$staged"
}
pruefe fremdbefunde

# Berichte.
abwarten
lake exe legal-demo > "$scratch_dir/demo.md"
python3 scripts/render_report.py "$scratch_dir/demo.json" "$scratch_dir/demo.md"
mv "$scratch_dir"/{axioms.txt,demo.json,demo.md} "$staged"/
mv "$staged"/* reports/

# Vergaberecht als JSON und Markdown für andere Programme, allein aus dem Archiv erzeugt.
python3 scripts/export_texts.py

# Befunde im gemeinsamen Format (results/) und Selbstausweis (formalisation.json).
python3 scripts/write_results.py

# Website aus den Berichten erzeugen.
python3 scripts/render_site.py
printf '%s\n' 'Berichte in reports/ und Website in docs/site/ aktualisiert.'
