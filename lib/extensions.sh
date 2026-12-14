#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2034  # EXT_DIR est consommé par les autres modules sourcés.
# Tahoe Kit — extensions GNOME Shell

EXT_DIR="$HOME/.local/share/gnome-shell/extensions"

KIT_EXTENSIONS=(
  user-theme@gnome-shell-extensions.gcampax.github.com
  blur-my-shell@aunetx
  dash2dock-lite@icedman.github.com
  compiz-alike-magic-lamp-effect@hermes83.github.com
  quick-settings-tweaks@qwreey
)

CONFLICT_EXTENSIONS=(
  ubuntu-dock@ubuntu.com
  dash-to-dock@micxgx.gmail.com
)

ext_install() {
  local zip

  if compgen -G "$PAYLOAD_DIR/extensions/*.zip" >/dev/null 2>&1; then
    for zip in "$PAYLOAD_DIR"/extensions/*.zip; do
      info "Extension : $(basename "$zip")"
      run gnome-extensions install --force "$zip"
    done
  else
    warn "Aucun zip dans payload/extensions : les extensions déjà installées sont conservées."
  fi

  local installed e
  installed="$(gnome-extensions list 2>/dev/null || true)"

  # Un seul dock à la fois.
  for e in "${CONFLICT_EXTENSIONS[@]}"; do
    if grep -qxF "$e" <<<"$installed"; then
      run gnome-extensions disable "$e" >/dev/null 2>&1 || true
    fi
  done

  for e in "${KIT_EXTENSIONS[@]}"; do
    if grep -qxF "$e" <<<"$installed"; then
      run gnome-extensions enable "$e" >/dev/null 2>&1 || true
    else
      warn "Extension absente : $e"
    fi
  done

  ok "Extensions configurées."
}
