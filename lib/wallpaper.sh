#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — fond d'écran fourni avec le kit (aucune génération à l'installation)

WALLPAPER_DIR="$HOME/.local/share/backgrounds/tahoe"
WALLPAPER_FILE="$WALLPAPER_DIR/tahoe.jpg"
WALLPAPER_SRC="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/assets/wallpaper/tahoe.jpg"

wallpaper_install() {
  [[ -f "$WALLPAPER_SRC" ]] || die "Fond d'écran fourni introuvable : $WALLPAPER_SRC"

  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} copie de $WALLPAPER_SRC vers $WALLPAPER_FILE"
    return 0
  fi

  info "Installation du fond d'écran…"
  mkdir -p "$WALLPAPER_DIR"
  cp -f "$WALLPAPER_SRC" "$WALLPAPER_FILE"

  gset org.gnome.desktop.background picture-uri "file://$WALLPAPER_FILE"
  gset org.gnome.desktop.background picture-uri-dark "file://$WALLPAPER_FILE"
  gset org.gnome.desktop.screensaver picture-uri "file://$WALLPAPER_FILE"

  ok "Fond d'écran installé dans $WALLPAPER_DIR."
}
