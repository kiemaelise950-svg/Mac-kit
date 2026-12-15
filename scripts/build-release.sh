#!/usr/bin/env bash
# Construit le paquet de release (tarball + SHA-256).
#
# Prérequis : payload/ rempli (voir payload/README.md), gh installé pour publier.
set -Eeuo pipefail

cd "$(dirname "$0")/.."

VERSION="$(cat VERSION)"
OUT="dist"

for dir in extensions gtk-4.0 firefox/chrome ulauncher; do
  if [[ ! -d "payload/$dir" ]]; then
    printf 'payload/%s manquant : impossible de construire la release.\n' "$dir" >&2
    exit 1
  fi
done

rm -rf "$OUT"
mkdir -p "$OUT"

printf 'Construction de tahoe-kit %s…\n' "$VERSION"
tar \
  --exclude-vcs \
  --exclude='./dist' \
  --exclude='./.git' \
  --exclude='*.log' \
  -czf "$OUT/tahoe-kit.tar.gz" .

(
  cd "$OUT"
  sha256sum tahoe-kit.tar.gz > tahoe-kit.tar.gz.sha256
)

# Copie du bootstrap à côté du paquet : le smoke test et le serveur local
# peuvent ainsi servir dist/ tel quel.
cp -a i "$OUT/i"

printf 'Paquet : %s/tahoe-kit.tar.gz (%s)\n' "$OUT" "$(du -h "$OUT/tahoe-kit.tar.gz" | cut -f1)"
printf 'Somme  : %s\n\n' "$(cat "$OUT/tahoe-kit.tar.gz.sha256")"

cat <<EOF
Publication :

  gh release create v$VERSION \\
    "$OUT/tahoe-kit.tar.gz" \\
    "$OUT/tahoe-kit.tar.gz.sha256" \\
    "$OUT/i" \\
    --title "Tahoe Kit $VERSION" \\
    --notes "Voir CHANGELOG.md"

L'asset « i » doit être publié tel quel : c'est la cible de la ligne unique.
EOF
