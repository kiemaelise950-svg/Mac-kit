#!/usr/bin/env bash
# Test de fumée de la vraie release : télécharge `i`, vérifie le SHA-256 du
# paquet, l'extrait, puis lance `--version` et `--help`.
#
# Usage :
#   ./tests/smoke.sh                         # sert dist/ en local
#   ./tests/smoke.sh https://…/releases/download/v0.2.0
#   TAHOE_BASE_URL=… ./tests/smoke.sh
set -Eeuo pipefail

cd "$(dirname "$0")/.."

BASE="${1:-${TAHOE_BASE_URL:-}}"
TMP="$(mktemp -d)"
SERVER_PID=""

cleanup() {
  if [[ -n "$SERVER_PID" ]]; then
    kill "$SERVER_PID" 2>/dev/null || true
  fi
  rm -rf "$TMP"
}
trap cleanup EXIT

if [[ -z "$BASE" ]]; then
  command -v python3 >/dev/null || { printf 'python3 requis pour le serveur local.\n' >&2; exit 1; }
  [[ -f dist/tahoe-kit.tar.gz && -f dist/tahoe-kit.tar.gz.sha256 && -f i ]] \
    || { printf "Assets absents : lance ./scripts/build-release.sh d'abord.\\n" >&2; exit 1; }

  python3 -m http.server 8765 --bind 127.0.0.1 --directory dist >/dev/null 2>&1 &
  SERVER_PID=$!
  BASE="http://127.0.0.1:8765"

  # Laisse le serveur démarrer sans dépendre d'un sleep fixe.
  for _ in $(seq 1 50); do
    curl -fsS --max-time 1 "$BASE/tahoe-kit.tar.gz.sha256" >/dev/null 2>&1 && break
    sleep 0.1
  done
fi

printf '• Téléchargement depuis %s\n' "$BASE"
curl -fsSL --retry 3 --max-time 120 "$BASE/i" -o "$TMP/i"
curl -fsSL --retry 3 --max-time 120 "$BASE/tahoe-kit.tar.gz" -o "$TMP/tahoe-kit.tar.gz"
curl -fsSL --retry 3 --max-time 120 "$BASE/tahoe-kit.tar.gz.sha256" -o "$TMP/tahoe-kit.tar.gz.sha256"

(
  cd "$TMP"
  sha256sum -c tahoe-kit.tar.gz.sha256
)

printf '• Bootstrap\n'
version="$(cat VERSION)"
got="$(TAHOE_BASE_URL="$BASE" TAHOE_HOME="$TMP/home" bash "$TMP/i" --version)"
[[ "$got" == "$version" ]] || {
  printf 'Version inattendue : %s (attendu %s)\n' "$got" "$version" >&2
  exit 1
}

help_out="$(TAHOE_BASE_URL="$BASE" TAHOE_HOME="$TMP/home" bash "$TMP/i" --help)"
grep -q 'Usage : tahoe' <<<"$help_out"

printf '• Intégrité du payload extrait\n'
manifest="$TMP/home/payload/extensions/manifest.tsv"
[[ -f "$manifest" ]] || { printf 'manifest.tsv absent du paquet.\n' >&2; exit 1; }
while IFS=$'\t' read -r uuid ext_version sha; do
  [[ -n "$uuid" ]] || continue
  file="$TMP/home/payload/extensions/${uuid}-v${ext_version}.zip"
  [[ -f "$file" ]] || { printf 'Zip absent : %s\n' "$file" >&2; exit 1; }
  actual="$(sha256sum "$file" | cut -d' ' -f1)"
  [[ "$actual" == "$sha" ]] || { printf 'SHA-256 invalide : %s\n' "$file" >&2; exit 1; }
done <"$manifest"

printf '✓ Smoke test OK (version %s)\n' "$version"
