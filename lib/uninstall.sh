#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — retour à l'état d'origine
#
# Si une sauvegarde ciblée existe (installations récentes), on restaure
# exactement les clés et fichiers touchés. Sinon, on applique le profil Ubuntu
# par défaut (installations antérieures).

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

# Nettoyage de secours pour les installations faites avant la sauvegarde
# ciblée : on ne touche qu'aux profils marqués par le kit.
restore_firefox_legacy() {
  local base profile
  for base in "$HOME/snap/firefox/common/.mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [[ -d "$base" ]] || continue
    while IFS= read -r profile; do
      [[ -f "$profile/.tahoe-kit-firefox" ]] || continue
      run rm -rf "$profile/chrome"
      run rm -f "$profile/.tahoe-kit-firefox"
      if (( ! DRY_RUN )) && [[ -f "$profile/prefs.js" ]]; then
        sed -i '/legacyUserProfileCustomizations/d' "$profile/prefs.js"
      fi
      ok "Thème Firefox retiré : $(basename "$profile")"
    done < <(find "$base" -maxdepth 1 -type d -name '*.default*' 2>/dev/null)
  done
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

  info "Désactivation des extensions du kit…"
  local e
  for e in "${KIT_EXTENSIONS[@]}"; do
    run gnome-extensions disable "$e" >/dev/null 2>&1 || true
  done

  info "Suppression du raccourci et du démarrage ULauncher…"
  ulauncher_shortcut_remove
  run pkill -x ulauncher >/dev/null 2>&1 || true

  if backup_exists; then
    info "Restauration du profil d'origine ($(backup_summary))…"
    restore_backup || warn "La restauration a rencontré des erreurs."
    ok "Profil d'origine restauré."
  else
    info "Aucune sauvegarde ciblée : application du profil Ubuntu par défaut…"
    apply_ubuntu_profile
    run gnome-extensions enable ubuntu-dock@ubuntu.com >/dev/null 2>&1 || true
    if (( ! DRY_RUN )); then
      dconf reset -f /org/gnome/shell/extensions/dash2dock-lite/ 2>/dev/null || true
      dconf reset -f /org/gnome/shell/extensions/blur-my-shell/ 2>/dev/null || true
    fi
    restore_firefox_legacy
    local autostart="$HOME/.config/autostart/ulauncher.desktop"
    if [[ -f "$autostart.tahoe-backup" ]]; then
      run mv "$autostart.tahoe-backup" "$autostart"
    else
      run rm -f "$autostart"
    fi
  fi

  info "Restauration de GTK4…"
  restore_gtk4

  # Fonds générés par le kit : plus référencés après restauration.
  run rm -rf "$HOME/.local/share/backgrounds/tahoe"

  if [[ "$(state_get ulauncher_installed)" == "1" ]]; then
    if ask_yesno "Désinstaller ULauncher (installé par le kit) ?" o; then
      run_sudo apt-get remove -y ulauncher >/dev/null 2>&1 || warn "Désinstallation d'ULauncher impossible."
    fi
  fi

  if ask_yesno "Supprimer aussi les thèmes et icônes MacTahoe ?" n; then
    run rm -rf "$HOME/.themes"/MacTahoe-*
    run rm -rf "$HOME/.local/share/icons"/MacTahoe*
    ok "Thèmes et icônes supprimés."
  fi

  if (( ! DRY_RUN )) && backup_exists; then
    rm -rf "$BACKUP_DIR"
  fi

  local f
  for f in installed phase mode gdm ulauncher firefox minimal ulauncher_installed; do
    state_clear "$f"
  done

  echo
  ok "Retour à Ubuntu terminé."
  info "Déconnecte-toi puis reconnecte-toi (ou redémarre) pour appliquer le thème d'origine et le GDM."
}
