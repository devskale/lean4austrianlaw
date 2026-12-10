#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p reports
scratch_dir="$(mktemp -d .inventory.XXXXXX)"
trap 'rm -rf -- "$scratch_dir"' EXIT

python3 - "$scratch_dir" <<'PY'
import json, subprocess, sys
from pathlib import Path
scratch = Path(sys.argv[1])
manifest = json.loads(Path("sources/manifest.json").read_text(encoding="utf-8"))
for source in [item for item in manifest["sources"] if item["role"] == "normative_source"]:
    source_id = source["id"]
    inventory = scratch / f"{source_id}.tsv"
    subprocess.run(["python3", "scripts/normset_inventory.py", "prepare", source_id, str(inventory)], check=True)
    checked = scratch / f"{source_id}.checked.tsv"
    with checked.open("w", encoding="utf-8") as output:
        subprocess.run(["lake", "exe", "legal-demo", "--inventory", source_id, str(inventory)],
                       check=True, stdout=output)
    name = source["abbreviation"].lower().replace(" ", "")
    subprocess.run(["python3", "scripts/normset_inventory.py", "report", source_id, str(checked),
                    f"reports/inventar-{name}.json", f"reports/inventar-{name}.md"], check=True)
    print(f"{source_id}: Inventar geprüft.")
PY
printf '%s\n' 'Berichte in reports/inventar-*.md und reports/inventar-*.json.'
