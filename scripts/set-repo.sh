#!/usr/bin/env bash
# Définit le dépôt GitHub du projet partout où le placeholder est présent.
#
# Usage : ./scripts/set-repo.sh moncompte/tahoe-kit
set -Eeuo pipefail

if [[ $# -ne 1 || "$1" != */* ]]; then
  printf 'Usage : %s <utilisateur>/<depot>\n' "$0" >&2
  exit 1
fi

repo="$1"
cd "$(dirname "$0")/.."

# Placeholder assemblé pour que ce script ne se modifie pas lui-même.
placeholder="TON-USER""/""tahoe-kit"

mapfile -t files < <(grep -rl --exclude-dir=.git "$placeholder" . || true)

if (( ${#files[@]} == 0 )); then
  printf 'Aucun placeholder trouvé (déjà configuré ?).\n'
  exit 0
fi

for f in "${files[@]}"; do
  sed -i "s|${placeholder}|${repo}|g" "$f"
  printf '  modifié : %s\n' "$f"
done

printf '\nDépôt défini : %s\n' "$repo"
printf 'Placeholder restant éventuel :\n  grep -rn "%s" . --exclude-dir=.git\n' "$placeholder"
