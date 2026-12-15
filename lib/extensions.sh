#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2034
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

ext_verify_payload() {
  local manifest="$PAYLOAD_DIR/extensions/manifest.tsv"
  [[ -f "$manifest" ]] || return 0

  local uuid version sha file got
  while IFS=$'\t' read -r uuid version sha; do
    [[ -n "$uuid" ]] || continue
    file="$PAYLOAD_DIR/extensions/${uuid}-v${version}.zip"
    [[ -f "$file" ]] || die "Extension manquante dans le payload : $(basename "$file")"
    got="$(sha256sum "$file" | cut -d' ' -f1)"
    [[ "$got" == "$sha" ]] || die "SHA-256 invalide pour $(basename "$file")"
  done <"$manifest"
}

ext_install() {
  local zip

  ext_verify_payload
  backup_extensions_state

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
