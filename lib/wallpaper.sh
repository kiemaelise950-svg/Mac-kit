#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — fond d'écran généré localement (aucun asset Apple redistribué)

WALLPAPER_DIR="$HOME/.local/share/backgrounds/tahoe"

wallpaper_generate() {
  need_cmd magick
  run mkdir -p "$WALLPAPER_DIR"

  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} génération des fonds Tahoe (jour/nuit)"
    return 0
  fi

  info "Génération du fond d'écran…"

  # Dégradé bleu inspiré de Tahoe, avec une lueur douce en haut.
  magick -size 3840x2160 gradient:'#62B5FF-#0E52C0' \
    \( -size 3840x2160 radial-gradient:'#FFFFFF55-#FFFFFF00' -gravity north -geometry +0+120 \) \
    -compose over -composite -quality 92 \
    "$WALLPAPER_DIR/tahoe-day.jpg"

  # Variante nuit : indigo profond.
  magick -size 3840x2160 gradient:'#1B2452-#04060F' \
    \( -size 3840x2160 plasma:'#3A2A78-#05060F' -blur 0x160 \) \
    -compose blend -define compose:args=40 -composite -quality 92 \
    "$WALLPAPER_DIR/tahoe-night.jpg"

  gsettings set org.gnome.desktop.background picture-uri "file://$WALLPAPER_DIR/tahoe-day.jpg"
  gsettings set org.gnome.desktop.background picture-uri-dark "file://$WALLPAPER_DIR/tahoe-night.jpg"
  gsettings set org.gnome.desktop.screensaver picture-uri "file://$WALLPAPER_DIR/tahoe-night.jpg"

  ok "Fonds Tahoe générés dans $WALLPAPER_DIR."
}
