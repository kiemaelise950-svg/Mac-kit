#!/usr/bin/env bash
# Vérifie la syntaxe de tous les scripts du kit.
set -euo pipefail

cd "$(dirname "$0")/.."

files=(i bin/tahoe lib/*.sh scripts/*.sh tests/*.sh)
status=0

for f in "${files[@]}"; do
  if ! bash -n "$f"; then
    echo "Syntaxe invalide : $f" >&2
    status=1
  fi
done

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -x "${files[@]}" || status=1
else
  echo "shellcheck absent : seule la syntaxe a été vérifiée." >&2
fi

if (( status == 0 )); then
  echo "OK : ${#files[@]} fichiers vérifiés."
fi
exit "$status"
