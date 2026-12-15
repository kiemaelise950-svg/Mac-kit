#!/usr/bin/env bash
# Remplit payload/ avec les composants vendorisés, sans dépendre du profil local :
#   - zips d'extensions GNOME (versions + SHA-256 épinglés dans manifest.lock)
#   - overrides GTK4 compilés depuis MacTahoe-gtk-theme
#   - thème Firefox extrait du même dépôt
#   - thème ULauncher + .deb vérifié
#
# Usage : ./scripts/fetch-payload.sh
set -Eeuo pipefail

cd "$(dirname "$0")/.."

# shellcheck source=../manifest.lock
source ./manifest.lock

PAYLOAD="payload"
EXT="$PAYLOAD/extensions"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$EXT" "$PAYLOAD/gtk-4.0" "$PAYLOAD/firefox/chrome" "$PAYLOAD/ulauncher/themes"

fail() { printf '✗ %s\n' "$*" >&2; exit 1; }
note() { printf '• %s\n' "$*"; }

command -v curl >/dev/null || fail "curl requis"
command -v git >/dev/null || fail "git requis"
command -v jq >/dev/null || fail "jq requis"
command -v unzip >/dev/null || fail "unzip requis"
command -v sassc >/dev/null || fail "sassc requis"
command -v glib-compile-resources >/dev/null || fail "libglib2.0-dev-bin requis"

fetch_url() {
  local url="$1" out="$2" sha="${3:-}" attempt
  for attempt in 1 2 3 4; do
    if curl -fsSL --http1.1 --retry 3 --retry-all-errors --retry-delay 1 \
      --max-time 180 "$url" -o "$out"; then
      if [[ -z "$sha" ]]; then
        return 0
      fi
      if [[ "$(sha256sum "$out" | cut -d' ' -f1)" == "$sha" ]]; then
        return 0
      fi
      printf '  ! SHA-256 inattendu (tentative %s), nouveau téléchargement…\n' "$attempt" >&2
      rm -f "$out"
    fi
    sleep 1
  done
  return 1
}

# Clone superficiel d'un commit précis, sans dépendre de la branche par défaut.
git_fetch_ref() {
  local url="$1" ref="$2" dest="$3"
  rm -rf "$dest"
  mkdir -p "$dest"
  git -C "$dest" init --quiet
  git -C "$dest" remote add origin "$url"
  git -C "$dest" fetch --quiet --depth 1 origin "$ref"
  git -C "$dest" checkout --quiet FETCH_HEAD
  local got
  got="$(git -C "$dest" rev-parse HEAD)"
  [[ "$got" == "$ref" ]] || fail "Commit inattendu pour $url : $got (attendu $ref)"
}

# --- Extensions GNOME ------------------------------------------------------
fetch_extensions() {
  local spec uuid version tag sha file meta_version
  note "Extensions GNOME (versions épinglées)"
  : >"$EXT/manifest.tsv"

  for spec in "${EXTENSION_SPECS[@]}"; do
    IFS='|' read -r uuid version tag sha <<<"$spec"
    file="$EXT/${uuid}-v${version}.zip"

    if [[ -f "$file" && "$(sha256sum "$file" | cut -d' ' -f1)" != "$sha" ]]; then
      printf '  ! zip local invalide, suppression : %s\n' "$(basename "$file")" >&2
      rm -f "$file"
    fi

    if [[ ! -f "$file" ]]; then
      local url="https://extensions.gnome.org/download-extension/${uuid}.shell-extension.zip?version_tag=${tag}"
      fetch_url "$url" "$file" "$sha" || fail "Téléchargement ou vérification impossible : $uuid v$version"
    fi

    meta_version="$(unzip -p "$file" metadata.json 2>/dev/null | jq -r '.version // empty' || true)"
    [[ "$meta_version" == "$version" ]] \
      || fail "$uuid : metadata.json annonce la version ${meta_version:-inconnue}, attendu $version"

    printf '%s\t%s\t%s\n' "$uuid" "$version" "$sha" >>"$EXT/manifest.tsv"
    printf '  %-55s v%s\n' "$uuid" "$version"
  done

  # Supprime les anciens zips qui ne correspondent plus au manifeste.
  local zip expected
  expected="$(awk -F'\t' '{ print $1 "-v" $2 ".zip" }' "$EXT/manifest.tsv")"
  for zip in "$EXT"/*.zip; do
    [[ -e "$zip" ]] || continue
    grep -qxF "$(basename "$zip")" <<<"$expected" || rm -f "$zip"
  done
}

# --- GTK4 ------------------------------------------------------------------
fetch_gtk4() {
  local repo="$WORK/MacTahoe-gtk-theme"
  note "Overrides GTK4 (compilation depuis $REF_MACTAHOE_GTK)"
  git_fetch_ref "$REPO_MACTAHOE_GTK" "$REF_MACTAHOE_GTK" "$repo"

  local src="$repo/src"
  cp "$src/sass/_gtk-base.scss" "$src/sass/_gtk-base-temp.scss"
  cp "$src/sass/_theme-options.scss" "$src/sass/_theme-options-temp.scss"

  # Mêmes options que le profil de référence du kit : accent bleu, GTK 4.16+
  # (propriétés CSS nommées) et fenêtres maximisées arrondies.
  sed -i "/\$theme/s/default/blue/" "$src/sass/_gtk-base-temp.scss"
  sed -i "/\$gnome_version/s/old/new/" "$src/sass/_gtk-base-temp.scss"
  sed -i "/\$max_window_style/s/square/round/" "$src/sass/_theme-options-temp.scss"

  rm -rf "$PAYLOAD/gtk-4.0"
  mkdir -p "$PAYLOAD/gtk-4.0/assets" "$PAYLOAD/gtk-4.0/windows-assets"

  sassc -t expanded "$src/main/gtk-4.0/gtk-Light.scss" "$PAYLOAD/gtk-4.0/gtk-Light.css"
  sassc -t expanded "$src/main/gtk-4.0/gtk-Dark.scss" "$PAYLOAD/gtk-4.0/gtk-Dark.css"

  cp -a "$src/assets/gtk/common-assets/assets/." "$PAYLOAD/gtk-4.0/assets/"
  mkdir -p "$PAYLOAD/gtk-4.0/assets/scalable"
  cp -a "$src/assets/gtk/scalable/." "$PAYLOAD/gtk-4.0/assets/scalable/"
  cp -a "$src/assets/gtk/windows-assets/titlebutton/." "$PAYLOAD/gtk-4.0/windows-assets/"

  # Liens relatifs : le payload doit fonctionner pour n'importe quel $HOME.
  ln -sfn gtk-Dark.css "$PAYLOAD/gtk-4.0/gtk.css"
  ln -sfn gtk-Dark.css "$PAYLOAD/gtk-4.0/gtk-dark.css"

  printf '  %s fichiers\n' "$(find "$PAYLOAD/gtk-4.0" -type f | wc -l)"
}

# --- Firefox ---------------------------------------------------------------
fetch_firefox() {
  local src="$WORK/MacTahoe-gtk-theme/other/firefox"
  note "Thème Firefox"
  rm -rf "$PAYLOAD/firefox/chrome"
  mkdir -p "$PAYLOAD/firefox/chrome"

  cp -a "$src/MacTahoe" "$PAYLOAD/firefox/chrome/"
  cp -a "$src/customChrome.css" "$src/userChrome.css" "$src/userContent.css" "$PAYLOAD/firefox/chrome/"
  printf '  %s fichiers\n' "$(find "$PAYLOAD/firefox/chrome" -type f | wc -l)"
}

# --- ULauncher -------------------------------------------------------------
fetch_ulauncher() {
  local repo="$WORK/ulauncher-liquid-glass"
  note "Thème ULauncher"
  git_fetch_ref "$REPO_ULAUNCHER_LG" "$REF_ULAUNCHER_LG" "$repo"

  rm -rf "$PAYLOAD/ulauncher/themes"
  mkdir -p "$PAYLOAD/ulauncher/themes"
  cp -a "$repo/liquid-glass-dark" "$repo/liquid-glass-light" "$PAYLOAD/ulauncher/themes/"

  note "ULauncher (.deb)"
  local deb="$PAYLOAD/ulauncher/ulauncher_5.16.3_all.deb"
  if [[ -f "$deb" && "$(sha256sum "$deb" | cut -d' ' -f1)" != "$ULAUNCHER_DEB_SHA256" ]]; then
    printf '  ! .deb local invalide, suppression\n' >&2
    rm -f "$deb"
  fi
  if [[ ! -f "$deb" ]]; then
    fetch_url "$ULAUNCHER_DEB_URL" "$deb" "$ULAUNCHER_DEB_SHA256" \
      || fail "Téléchargement ou vérification du .deb ULauncher impossible"
  fi
  printf '  %s (%s)\n' "$deb" "$(du -h "$deb" | cut -f1)"
}

fetch_extensions
fetch_gtk4
fetch_firefox
fetch_ulauncher

# --- Résumé ----------------------------------------------------------------
printf '\nPayload prêt :\n'
du -sh "$PAYLOAD"/* 2>/dev/null | sort -h
printf '\nÉtape suivante : ./scripts/build-release.sh\n'
