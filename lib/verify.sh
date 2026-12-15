#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — vérification de l'installation (doctor)

V_PASS=0
V_FAIL=0
V_WARN=0

v_pass() { V_PASS=$((V_PASS + 1)); printf '  %s✓%s %s\n' "$C_GREEN" "$C_RESET" "$1"; }
v_fail() {
  V_FAIL=$((V_FAIL + 1))
  printf '  %s✗%s %s\n' "$C_RED" "$C_RESET" "$1"
  if [[ -n "${2:-}" ]]; then
    printf '    %s→ %s%s\n' "$C_DIM" "$2" "$C_RESET"
  fi
  return 0
}
v_warn() { V_WARN=$((V_WARN + 1)); printf '  %s!%s %s\n' "$C_YELLOW" "$C_RESET" "$1"; }

verify_run() {
  V_PASS=0
  V_FAIL=0
  V_WARN=0

  ui_header "Vérification de l'installation"

  local gtk icons shell cursor font
  gtk="$(gsettings get org.gnome.desktop.interface gtk-theme | tr -d "'")"
  icons="$(gsettings get org.gnome.desktop.interface icon-theme | tr -d "'")"
  cursor="$(gsettings get org.gnome.desktop.interface cursor-theme | tr -d "'")"
  font="$(gsettings get org.gnome.desktop.interface font-name | tr -d "'")"
  shell="$(dconf read /org/gnome/shell/extensions/user-theme/name 2>/dev/null | tr -d "'")"

  if [[ "$gtk" == "MacTahoe-Dark" ]]; then v_pass "Thème GTK : $gtk"; else v_fail "Thème GTK : $gtk" "attendu MacTahoe-Dark"; fi
  if [[ "$icons" == "MacTahoe" ]]; then v_pass "Icônes : $icons"; else v_fail "Icônes : $icons" "attendu MacTahoe"; fi
  if [[ "$shell" == "MacTahoe-Dark" ]]; then v_pass "Thème Shell : $shell"; else v_fail "Thème Shell : ${shell:-aucun}" "attendu MacTahoe-Dark"; fi
  if [[ "$cursor" == "MacTahoe-dark" ]]; then v_pass "Curseur : $cursor"; else v_fail "Curseur : ${cursor:-aucun}" "attendu MacTahoe-dark"; fi
  if [[ "$font" == "Ubuntu Sans 11" ]]; then v_pass "Police d'interface : $font"; else v_fail "Police d'interface : ${font:-aucune}" "attendu Ubuntu Sans 11"; fi

  local enabled
  enabled="$(gnome-extensions list --enabled 2>/dev/null || true)"

  local dockdir="$EXT_DIR/dash2dock-lite@icedman.github.com/schemas"
  local blurdir="$EXT_DIR/blur-my-shell@aunetx/schemas"

  if grep -qx 'user-theme@gnome-shell-extensions.gcampax.github.com' <<<"$enabled"; then
    v_pass "Extension user-theme active"
  else
    v_fail "Extension user-theme inactive"
  fi
  if grep -qx 'dash2dock-lite@icedman.github.com' <<<"$enabled"; then
    v_pass "Dash2Dock actif"
  else
    v_fail "Dash2Dock inactif"
  fi
  if grep -qx 'blur-my-shell@aunetx' <<<"$enabled"; then
    v_pass "Blur my Shell actif"
  else
    v_fail "Blur my Shell inactif"
  fi
  if grep -qx 'compiz-alike-magic-lamp-effect@hermes83.github.com' <<<"$enabled"; then
    v_pass "Magic Lamp actif"
  else
    v_fail "Magic Lamp inactif"
  fi

  if grep -qx 'ubuntu-dock@ubuntu.com' <<<"$enabled"; then
    v_fail "Ubuntu Dock encore actif" "conflit avec Dash2Dock"
  else
    v_pass "Ubuntu Dock désactivé"
  fi

  if [[ -d "$dockdir" ]] \
    && [[ "$(gsettings --schemadir "$dockdir" get org.gnome.shell.extensions.dash2dock-lite lamp-app-animation 2>/dev/null)" == "true" ]]; then
    v_pass "Intégration Magic Lamp ↔ Dash2Dock"
  else
    v_fail "Intégration Magic Lamp ↔ Dash2Dock" "lamp-app-animation doit être true"
  fi

  if [[ -d "$dockdir" ]] \
    && [[ "$(gsettings --schemadir "$dockdir" get org.gnome.shell.extensions.dash2dock-lite autohide-dash 2>/dev/null)" == "true" ]]; then
    v_pass "Dock masquable"
  else
    v_fail "Dock masquable" "autohide-dash doit être true"
  fi

  if [[ -d "$blurdir" ]] \
    && [[ "$(gsettings --schemadir "$blurdir" get org.gnome.shell.extensions.blur-my-shell.applications blur 2>/dev/null)" == "true" ]]; then
    v_pass "Flou des applications actif"
  else
    v_warn "Flou des applications inactif (normal en mode léger)"
  fi

  if [[ -d "$blurdir" ]] \
    && [[ "$(gsettings --schemadir "$blurdir" get org.gnome.shell.extensions.blur-my-shell.panel pipeline-dark 2>/dev/null)" == "'pipeline_liquid_glass'" ]]; then
    v_pass "Panneau Liquid Glass"
  else
    v_fail "Panneau Liquid Glass" "pipeline-dark doit être pipeline_liquid_glass"
  fi

  if fc-list 2>/dev/null | grep -i 'Inter:' >/dev/null; then
    v_pass "Police Inter présente"
  else
    v_fail "Police Inter absente"
  fi

  local wallpaper
  wallpaper="$(gsettings get org.gnome.desktop.background picture-uri | tr -d "'" | sed 's|^file://||')"
  if [[ -f "$wallpaper" ]]; then
    v_pass "Fond d'écran présent"
  else
    v_warn "Fond d'écran introuvable : ${wallpaper:-aucun}"
  fi

  if gdm_status; then
    v_pass "GDM Tahoe installé"
  else
    v_warn "GDM Tahoe non appliqué (optionnel)"
  fi

  if pgrep -x ulauncher >/dev/null 2>&1; then
    v_pass "ULauncher en cours d'exécution"
  else
    v_warn "ULauncher non démarré"
  fi

  if gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null \
    | grep -q 'custom-keybindings/ulauncher/'; then
    v_pass "Raccourci ULauncher (Super+Espace)"
  else
    v_warn "Raccourci ULauncher absent"
  fi

  local js
  js="$(journalctl --user --since '30 minutes ago' --no-pager 2>/dev/null | grep -c 'JS ERROR' || true)"
  if (( js == 0 )); then
    v_pass "Aucune erreur JS récente"
  else
    v_warn "$js erreur(s) JS récente(s) dans le journal"
  fi

  echo
  ui_rule
  printf 'Score : %s%d/%d%s' "$C_BOLD" "$V_PASS" "$((V_PASS + V_FAIL))" "$C_RESET"
  if (( V_WARN )); then
    printf '  ·  %s%d avertissement(s)%s' "$C_YELLOW" "$V_WARN" "$C_RESET"
  fi
  printf '\n'

  (( V_FAIL == 0 ))
}
