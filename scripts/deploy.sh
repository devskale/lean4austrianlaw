#!/usr/bin/env bash
# Arbeitsstand auf einem Rechner prüfen und nur nach bestandenem Gesamtlauf auf einem zweiten ausliefern.
# Aufruf: bash scripts/deploy.sh [--nur-pruefen]
# Ausgeliefert wird genau der geprüfte Stand. Antwortet die Seite danach nicht mit ihm, gilt wieder der vorige.
set -euo pipefail

check_host="${PRUEF_HOST:-ubugrill}"
deploy_host="${DEPLOY_HOST:-dgx}"
port="${DEPLOY_PORT:-8795}"
check_dir="code/lean4austrianlaw-pruefung"  # im Heimatverzeichnis des jeweiligen Rechners
deploy_dir="code/lean4austrianlaw-web"
keep=5  # so viele ausgelieferte Stände bleiben für den Rückweg liegen

only_check=""
if [[ "${1:-}" == "--nur-pruefen" && "$#" == 1 ]]; then
  only_check=1
elif [[ "$#" != 0 ]]; then
  printf '%s\n' 'Verwendung: bash scripts/deploy.sh [--nur-pruefen]' >&2
  exit 2
fi

cd "$(dirname "$0")/.."
tmp="$(mktemp -d /tmp/lal.XXXXXX)"  # kurzer Pfad, sonst ist der Name des SSH-Sockets zu lang
ssh_options=(-o BatchMode=yes -o ConnectTimeout=10 -o ControlMaster=auto -o ControlPersist=60 -o "ControlPath=$tmp/%C")
aufraeumen() {
  ssh "${ssh_options[@]}" -O exit "$check_host" 2>/dev/null || true
  ssh "${ssh_options[@]}" -O exit "$deploy_host" 2>/dev/null || true
  rm -rf -- "$tmp"
}
trap aufraeumen EXIT
remote() { local host="$1"; shift; ssh "${ssh_options[@]}" "$host" "$@"; }
schritt() { printf '== %s (%s s)\n' "$1" "$SECONDS"; }

commit="$(git rev-parse --short HEAD)"
[[ -z "$(git status --porcelain)" ]] || commit="$commit-geaendert"
release="$(date -u +%Y%m%dT%H%M%SZ)-$commit"

schritt "Stand $commit nach $check_host übertragen"
remote "$check_host" "mkdir -p $check_dir/repo"
rsync -az --delete -e "ssh ${ssh_options[*]}" \
  --exclude /.git --exclude /.lake --exclude /.links --exclude /.work --exclude /.claude \
  --exclude /entwuerfe --exclude __pycache__ --exclude .DS_Store \
  ./ "$check_host:$check_dir/repo/"

schritt "Gesamtlauf auf $check_host"
# Die Sperre hält zwei gleichzeitige Läufe auseinander; das Paket entsteht noch unter ihr.
# legal-demo außerhalb des Repos ist immer der zuletzt bestandene Stand, für Programme, die es per SSH aufrufen (RAXS).
if ! remote "$check_host" "cd $check_dir && exec 9>sperre && { flock -n 9 || { echo 'Dort läuft schon eine Prüfung.'; exit 1; }; } &&
    export PATH=\"\$HOME/.elan/bin:\$PATH\" && cd repo && nice bash scripts/verify.sh &&
    rm -rf ../paket && bash scripts/site_bundle.sh ../paket &&
    cp .lake/build/bin/legal-demo ../legal-demo.neu && mv ../legal-demo.neu ../legal-demo &&
    printf '{\"release\": \"%s\"}\n' '$release' > ../paket/stand.json && tar -C ../paket -czf ../$release.tgz ." \
    > "$tmp/pruefung.log" 2>&1 < /dev/null; then
  tail -n 40 "$tmp/pruefung.log" >&2
  printf '%s\n' 'Prüfung nicht bestanden, nichts ausgeliefert.' >&2
  exit 1
fi
grep -E '^(Axiomprüfung|Wortlaut|Gegenprobe|Eingabe|Fristen|[0-9]+ Aussagen)' "$tmp/pruefung.log" || true
remote "$check_host" "cat $check_dir/$release.tgz && rm $check_dir/$release.tgz" > "$tmp/paket.tgz"

# Der Lauf erzeugt Berichte und Website neu. Weichen sie von den hiesigen ab, sind die hiesigen veraltet.
mkdir "$tmp/paket"
tar -xzf "$tmp/paket.tgz" -C "$tmp/paket"
for path in docs/site reports results formalisation.json; do
  diff -rq -x build.txt "$path" "$tmp/paket/$path" || true
done > "$tmp/veraltet"
if [[ -s "$tmp/veraltet" ]]; then
  printf '%s\n' 'Hinweis: erzeugte Dateien hier sind veraltet:'
  sed "s|$tmp/paket/|geprüft: |" "$tmp/veraltet"
fi
if [[ -n "$only_check" ]]; then
  schritt "Geprüft, nichts ausgeliefert"
  exit 0
fi

schritt "Ausliefern auf $deploy_host"
remote "$deploy_host" "set -e; mkdir -p $deploy_dir/releases/$release; tar -xzf - -C $deploy_dir/releases/$release" < "$tmp/paket.tgz"
# Eigener Benutzerdienst, nur lokal auf dem Rechner. `current` wird atomar umgehängt und die Seite dort geprüft.
remote "$deploy_host" "bash -s" <<REMOTE
set -euo pipefail
cd $deploy_dir
umhaengen() { ln -sfn "\$1" current.neu; mv -T current.neu current; }
previous="\$(readlink current || true)"
umhaengen releases/$release
unit="\$HOME/.config/systemd/user/lean4austrianlaw-web.service"
mkdir -p "\$(dirname "\$unit")"
cat > unit.neu <<UNIT
[Unit]
Description=lean4austrianlaw Website (statisch)

[Service]
ExecStart=/usr/bin/python3 -m http.server $port --bind 127.0.0.1 --directory %h/$deploy_dir/current
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
UNIT
if cmp -s unit.neu "\$unit"; then
  rm unit.neu
  systemctl --user start lean4austrianlaw-web.service
else
  mv unit.neu "\$unit"
  systemctl --user daemon-reload
  systemctl --user enable --quiet lean4austrianlaw-web.service
  systemctl --user restart lean4austrianlaw-web.service
fi
url=http://127.0.0.1:$port
for _ in \$(seq 20); do
  if curl -sf -m 2 "\$url/stand.json" | cmp -s - releases/$release/stand.json &&
      curl -sf -m 2 "\$url/docs/site/index.html" | cmp -s - releases/$release/docs/site/index.html; then
    ls -1 releases | sort -r | tail -n +$((keep + 1)) | sed 's|^|releases/|' | xargs -r rm -rf --
    exit 0
  fi
  sleep 0.25
done
if [[ -n "\$previous" ]]; then
  umhaengen "\$previous"
  echo "Die Seite antwortet nicht mit dem neuen Stand; zurück auf \$previous." >&2
else
  echo 'Die Seite antwortet nicht mit dem neuen Stand; einen vorigen gibt es nicht.' >&2
fi
exit 1
REMOTE

schritt "Ausgeliefert: $release"
printf 'Ansehen: ssh -fN -L %s:127.0.0.1:%s %s, dann http://localhost:%s/docs/site/index.html\n' "$port" "$port" "$deploy_host" "$port"
