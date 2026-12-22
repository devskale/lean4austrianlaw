#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
# Zielverzeichnis der Berichte; der Gesamtlauf übergibt ein Zwischenverzeichnis.
reports_dir="${1:-reports}"
mkdir -p "$reports_dir"
scratch_dir="$(mktemp -d .inventory.XXXXXX)"
trap 'rm -rf -- "$scratch_dir"' EXIT

python3 - "$scratch_dir" "$reports_dir" <<'PY'
import json, subprocess, sys
from pathlib import Path
sys.path.insert(0, "scripts")
from fetch_sources import slug
scratch, reports = map(Path, sys.argv[1:])
manifest = json.loads(Path("sources/manifest.json").read_text(encoding="utf-8"))
for source in [item for item in manifest["sources"] if item["role"] == "normative_source"]:
    source_id = source["id"]
    inventory = scratch / f"{source_id}.tsv"
    subprocess.run(["python3", "scripts/normset_inventory.py", "prepare", source_id, str(inventory)], check=True)
    checked = scratch / f"{source_id}.checked.tsv"
    with checked.open("w", encoding="utf-8") as output:
        run = subprocess.run(["lake", "exe", "legal-demo", "--inventory", source_id, str(inventory)],
                             stdout=output, stderr=subprocess.PIPE, text=True)
    expected = source.get("inventoryExpectation", "complete")
    name = slug(source["abbreviation"])
    if run.returncode != 0:
        # Eine erwartete Ablehnung ist ein dokumentierter Befund, kein Fehler des Laufs.
        if expected != "incomplete" or "nicht lückenlos" not in run.stderr:
            sys.stderr.write(run.stderr)
            raise SystemExit(f"{source_id}: Inventar unerwartet abgelehnt.")
        checked.write_text("", encoding="utf-8")
    elif expected == "incomplete":
        raise SystemExit(f"{source_id}: Die erwartete Ablehnung des Inventars ist ausgeblieben.")
    subprocess.run(["python3", "scripts/normset_inventory.py", "report", source_id, str(checked),
                    f"{reports}/inventar-{name}.json", f"{reports}/inventar-{name}.md",
                    "--rejected", run.stderr.strip()] if run.returncode != 0 else
                    ["python3", "scripts/normset_inventory.py", "report", source_id, str(checked),
                     f"{reports}/inventar-{name}.json", f"{reports}/inventar-{name}.md"], check=True)
    print(f"{source_id}: Inventar {'erwartet abgelehnt' if run.returncode else 'geprüft'}.")
PY
printf '%s\n' "Berichte in $reports_dir/inventar-*.md und $reports_dir/inventar-*.json."
