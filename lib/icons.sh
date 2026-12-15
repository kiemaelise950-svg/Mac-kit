#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — icônes MacTahoe et police Inter

ICONS_DIR="${ICONS_DIR:-$HOME/.local/share/icons}"

icons_install() {
  local repo="$CACHE_DIR/src/MacTahoe-icon-theme"
  ensure_repo "$REPO_MACTAHOE_ICONS" "$REF_MACTAHOE_ICONS" "$repo"

  info "Installation des icônes MacTahoe…"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} (cd $repo && ./install.sh -t all -d $ICONS_DIR)"
  else
    ( cd "$repo" && ./install.sh -t all -d "$ICONS_DIR" )
  fi

  if (( ! DRY_RUN )) && [[ ! -d "$ICONS_DIR/MacTahoe" ]]; then
    die "Icônes MacTahoe absentes après installation."
  fi

  ok "Icônes MacTahoe installées."
}

font_install() {
  local dir="$HOME/.local/share/fonts/inter"
  local zip="$CACHE_DIR/Inter-${INTER_VERSION}.zip"

  if compgen -G "$dir/*.otf" >/dev/null 2>&1; then
    ok "Police Inter déjà présente."
    return 0
  fi

  if [[ ! -f "$zip" ]]; then
    info "Téléchargement de la police Inter ${INTER_VERSION}…"
    run curl -fsSL "$INTER_URL" -o "$zip"
  fi

  run mkdir -p "$dir" "$CACHE_DIR/inter"

  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} extraction et installation des .otf"
    return 0
  fi

  unzip -o -q "$zip" -d "$CACHE_DIR/inter"
  find "$CACHE_DIR/inter" -name '*.otf' -exec cp -f {} "$dir" \;
  fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
  ok "Police Inter installée."
}
