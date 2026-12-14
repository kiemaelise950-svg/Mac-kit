#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — retour à Ubuntu d'origine

apply_ubuntu_profile() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} dconf load (profil Ubuntu)"
    return 0
  fi

  dconf load / <<'EOF'
[org/gnome/desktop/interface]
gtk-theme='Yaru-dark'
icon-theme='Yaru'
cursor-theme='Yaru'
cursor-size=24
color-scheme='prefer-dark'
accent-color='blue'
font-name='Ubuntu Sans 11'
document-font-name='Sans 11'
monospace-font-name='Ubuntu Sans Mono 11'
text-scaling-factor=1.0

[org/gnome/desktop/wm/preferences]
button-layout='appmenu:minimize,maximize,close'

[org/gnome/desktop/background]
picture-options='zoom'
picture-uri='file:///usr/share/backgrounds/ubuntu-wallpaper-d.png'
picture-uri-dark='file:///usr/share/backgrounds/ubuntu-wallpaper-d.png'

[org/gnome/desktop/screensaver]
picture-options='zoom'
picture-uri='file:///usr/share/backgrounds/ubuntu-wallpaper-d.png'

[org/gnome/shell/extensions/user-theme]
name=''

[org/gnome/shell/extensions/dash-to-dock]
dock-position='LEFT'
extend-height=true
dock-fixed=true
autohide=false
EOF
  ok "Profil Ubuntu restauré."
}

restore_gtk4() {
  local dest="$HOME/.config/gtk-4.0"
  local backup="$HOME/.config/gtk-4.0.tahoe-backup"

  if [[ -d "$backup" ]]; then
    run rm -rf "$dest"
    run mv "$backup" "$dest"
    ok "GTK4 d'origine restauré."
  elif [[ -f "$dest/.tahoe-kit" ]]; then
    run rm -rf "$dest"
    ok "GTK4 MacTahoe retiré (aucune config d'origine à restaurer)."
  else
    info "Aucune sauvegarde GTK4 : rien à restaurer."
  fi
}

uninstall_run() {
  ui_header "Retour à Ubuntu d'origine"
  warn "Cette action restaure le thème Ubuntu et désactive les extensions du kit."

  if ! ask_yesno "Confirmer le retour à Ubuntu ?" n; then
    info "Annulé."
    return 0
  fi

  info "Restauration du GDM…"
  gdm_restore || true

  info "Restauration des réglages Ubuntu…"
  apply_ubuntu_profile

  info "Désactivation des extensions du kit…"
  local e
  for e in "${KIT_EXTENSIONS[@]}"; do
    run gnome-extensions disable "$e" >/dev/null 2>&1 || true
  done
  run gnome-extensions enable ubuntu-dock@ubuntu.com >/dev/null 2>&1 || true

  info "Suppression du raccourci et du démarrage ULauncher…"
  ulauncher_shortcut_remove
  local autostart="$HOME/.config/autostart/ulauncher.desktop"
  if [[ -f "$autostart.tahoe-backup" ]]; then
    run mv "$autostart.tahoe-backup" "$autostart"
  else
    run rm -f "$autostart"
  fi
  run pkill -x ulauncher >/dev/null 2>&1 || true

  if (( ! DRY_RUN )); then
    dconf reset -f /org/gnome/shell/extensions/dash2dock-lite/ 2>/dev/null || true
    dconf reset -f /org/gnome/shell/extensions/blur-my-shell/ 2>/dev/null || true
  fi

  info "Restauration de GTK4…"
  restore_gtk4

  if ask_yesno "Supprimer aussi les thèmes et icônes MacTahoe ?" n; then
    run rm -rf "$HOME/.themes"/MacTahoe-*
    run rm -rf "$HOME/.local/share/icons"/MacTahoe*
    ok "Thèmes et icônes supprimés."
  fi

  state_clear installed
  echo
  ok "Retour à Ubuntu terminé."
  info "Redémarre pour appliquer le GDM d'origine."
}
