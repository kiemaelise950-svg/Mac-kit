#!/usr/bin/env bash
# Remplit payload/ avec les composants vendorisés :
#   - zips d'extensions GNOME (versions épinglées)
#   - overrides GTK4
#   - thème Firefox
#   - thème ULauncher + .deb
#
# Usage : ./scripts/fetch-payload.sh
set -Eeuo pipefail

cd "$(dirname "$0")/.."

SHELL_VERSION="${SHELL_VERSION:-50}"
PAYLOAD="payload"
EXT="$PAYLOAD/extensions"
UA_DEB_URL="https://github.com/Ulauncher/Ulauncher/releases/download/5.16.3/ulauncher_5.16.3_all.deb"

mkdir -p "$EXT" "$PAYLOAD/gtk-4.0" "$PAYLOAD/firefox/chrome" "$PAYLOAD/ulauncher/themes"
: >"$EXT/manifest.tsv"

fail() { printf '✗ %s\n' "$*" >&2; exit 1; }
note() { printf '• %s\n' "$*"; }

command -v curl >/dev/null || fail "curl requis"
command -v jq >/dev/null || fail "jq requis"

# EGO est parfois servi par un nœud au certificat incorrect : on réessaie.
fetch_ego_json() {
  local url="$1" out="$2" attempt
  for attempt in 1 2 3 4 5; do
    if curl -fsS --http1.1 --retry 2 --retry-delay 1 --max-time 20 "$url" -o "$out"; then
      return 0
    fi
    sleep 1
  done
  return 1
}

# --- Extensions GNOME ------------------------------------------------------
fetch_ext() {
  local uuid="$1"
  local info version download file url

  fetch_ego_json \
    "https://extensions.gnome.org/extension-info/?uuid=${uuid}&shell_version=${SHELL_VERSION}" \
    "$EXT/.info.json" \
    || fail "EGO injoignable pour $uuid"

  version="$(jq -r '.version // empty' "$EXT/.info.json")"
  download="$(jq -r '.download_url // empty' "$EXT/.info.json")"
  [[ -n "$version" && -n "$download" ]] || fail "Extension introuvable pour GNOME $SHELL_VERSION : $uuid"

  if [[ "$download" == http* ]]; then
    url="$download"
  else
    url="https://extensions.gnome.org${download}"
  fi

  file="$EXT/${uuid}-v${version}.zip"
  if [[ ! -f "$file" ]]; then
    curl -fsSL --http1.1 --retry 3 --retry-all-errors --retry-delay 1 \
      --max-time 120 "$url" -o "$file" \
      || fail "Téléchargement impossible : $uuid"
  fi

  printf '%s\t%s\t%s\n' "$uuid" "$version" "$(sha256sum "$file" | cut -d' ' -f1)" >>"$EXT/manifest.tsv"
  printf '  %-55s v%s\n' "$uuid" "$version"
}

note "Extensions GNOME (Shell $SHELL_VERSION)"
fetch_ext user-theme@gnome-shell-extensions.gcampax.github.com
fetch_ext blur-my-shell@aunetx
fetch_ext dash2dock-lite@icedman.github.com
fetch_ext compiz-alike-magic-lamp-effect@hermes83.github.com
fetch_ext quick-settings-tweaks@qwreey

# --- GTK4 ------------------------------------------------------------------
note "Overrides GTK4"
rm -rf "$PAYLOAD/gtk-4.0"
mkdir -p "$PAYLOAD/gtk-4.0"
if [[ -d "$HOME/.config/gtk-4.0.mactahoe" ]]; then
  cp -a "$HOME/.config/gtk-4.0.mactahoe/." "$PAYLOAD/gtk-4.0/"
elif [[ -d "$HOME/.config/gtk-4.0" ]]; then
  cp -a "$HOME/.config/gtk-4.0/." "$PAYLOAD/gtk-4.0/"
else
  fail "Aucun dossier GTK4 MacTahoe trouvé"
fi
printf '  %s fichiers\n' "$(find "$PAYLOAD/gtk-4.0" -type f | wc -l)"

# --- Firefox ---------------------------------------------------------------
note "Thème Firefox"
rm -rf "$PAYLOAD/firefox/chrome"
mkdir -p "$PAYLOAD/firefox/chrome"
fx_src=""
for candidate in \
  "$HOME/snap/firefox/common/.mozilla/firefox/firefox-themes" \
  "$HOME/.mozilla/firefox/firefox-themes"; do
  [[ -d "$candidate" ]] && fx_src="$candidate" && break
done
if [[ -n "$fx_src" ]]; then
  cp -a "$fx_src/." "$PAYLOAD/firefox/chrome/"
  printf '  source : %s\n' "$fx_src"
else
  printf '  ! thème Firefox introuvable, étape ignorée\n'
fi

# --- ULauncher -------------------------------------------------------------
note "Thème ULauncher"
rm -rf "$PAYLOAD/ulauncher/themes"
mkdir -p "$PAYLOAD/ulauncher/themes"
ua_src="$HOME/.local/src/ulauncher-liquid-glass"
if [[ -d "$ua_src/liquid-glass-dark" ]]; then
  cp -a "$ua_src/liquid-glass-dark" "$ua_src/liquid-glass-light" "$PAYLOAD/ulauncher/themes/"
  printf '  thèmes copiés depuis %s\n' "$ua_src"
else
  printf '  ! dépôt ULauncher introuvable, étape ignorée\n'
fi

note "ULauncher (.deb)"
ua_deb="$PAYLOAD/ulauncher/ulauncher_5.16.3_all.deb"
if [[ ! -f "$ua_deb" ]]; then
  curl -fsSL --http1.1 --retry 3 --retry-all-errors --retry-delay 1 \
    --max-time 180 "$UA_DEB_URL" -o "$ua_deb" \
    || printf '  ! téléchargement du .deb impossible\n'
fi
[[ -f "$ua_deb" ]] && printf '  %s (%s)\n' "$ua_deb" "$(du -h "$ua_deb" | cut -f1)"

rm -f "$EXT/.info.json"

# --- Résumé ----------------------------------------------------------------
printf '\nPayload prêt :\n'
du -sh "$PAYLOAD"/* 2>/dev/null | sort -h
printf '\nÉtape suivante : ./scripts/build-release.sh\n'
