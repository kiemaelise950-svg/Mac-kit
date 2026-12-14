#!/usr/bin/env bash
# Tahoe Kit — bootstrap (point d'entrée de la ligne unique)
#
#   curl -fsSL https://github.com/kiemaelise950-svg/Mac-kit/releases/latest/download/i \
#     -o /tmp/tahoe && bash /tmp/tahoe
#
# Le script télécharge le paquet versionné, vérifie son SHA-256,
# l'extrait puis lance le vrai programme.
set -Eeuo pipefail

REPO="${TAHOE_REPO:-kiemaelise950-svg/Mac-kit}"
CHANNEL="${TAHOE_CHANNEL:-latest}"
DEST="${TAHOE_HOME:-$HOME/.local/share/tahoe-kit}"

if (( EUID == 0 )); then
  printf 'Ne pas lancer en root.\n' >&2
  exit 1
fi

if [[ -n "${TAHOE_DEV_DIR:-}" ]]; then
  exec bash "$TAHOE_DEV_DIR/bin/tahoe" "$@"
fi

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'Requis mais absent : %s\n' "$1" >&2
    exit 1
  }
}
need curl
need tar
need sha256sum

BASE="${TAHOE_BASE_URL:-https://github.com/${REPO}/releases/${CHANNEL}/download}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

printf '\n  Tahoe Kit — téléchargement…\n'
curl -fsSL "$BASE/tahoe-kit.tar.gz" -o "$TMP/tahoe-kit.tar.gz"
curl -fsSL "$BASE/tahoe-kit.tar.gz.sha256" -o "$TMP/tahoe-kit.tar.gz.sha256"

printf '  Vérification SHA-256… '
(
  cd "$TMP"
  sha256sum -c tahoe-kit.tar.gz.sha256 >/dev/null
)
printf 'OK\n'

mkdir -p "$DEST"
tar -xzf "$TMP/tahoe-kit.tar.gz" -C "$DEST"

if [[ ! -f "$DEST/bin/tahoe" ]]; then
  printf 'Paquet invalide : bin/tahoe absent.\n' >&2
  exit 1
fi

exec bash "$DEST/bin/tahoe" "$@"
