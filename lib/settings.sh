#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — réglages du bureau
#
# Ces valeurs reproduisent le profil de référence du kit :
# dock flottant masquable, panneau Liquid Glass, icônes MacTahoe,
# police Ubuntu Sans 11 (échelle 1.22), horloge 24 h, batterie en %.

settings_apply() {
  local mode="${1:-normal}"
  settings_theme
  settings_desktop
  settings_shortcuts
  settings_blur "$mode"
  settings_dock "$mode"
  settings_gtk4
  ok "Réglages appliqués (mode $mode)."
}

settings_theme() {
  # --- Apparence -----------------------------------------------------------
  gset org.gnome.desktop.interface gtk-theme "'MacTahoe-Dark'"
  gset org.gnome.desktop.interface icon-theme "'MacTahoe'"
  gset org.gnome.desktop.interface cursor-theme "'MacTahoe-dark'"
  gset org.gnome.desktop.interface cursor-size 24
  gset org.gnome.desktop.interface color-scheme "'prefer-dark'"
  gset org.gnome.desktop.interface accent-color "'blue'"

  # --- Typographie ---------------------------------------------------------
  gset org.gnome.desktop.interface font-name "'Ubuntu Sans 11'"
  gset org.gnome.desktop.interface document-font-name "'Sans 11'"
  gset org.gnome.desktop.interface monospace-font-name "'Ubuntu Sans Mono 11'"
  gset org.gnome.desktop.interface text-scaling-factor 1.22

  # --- Barre supérieure ----------------------------------------------------
  gset org.gnome.desktop.interface clock-format "'24h'"
  gset org.gnome.desktop.interface clock-show-date true
  gset org.gnome.desktop.interface clock-show-seconds false
  gset org.gnome.desktop.interface clock-show-weekday false
  gset org.gnome.desktop.interface show-battery-percentage true
  gset org.gnome.desktop.interface enable-animations true
  gset org.gnome.desktop.interface enable-hot-corners false

  # --- Fenêtres ------------------------------------------------------------
  gset org.gnome.desktop.wm.preferences button-layout "'close,minimize,maximize:'"
  gset org.gnome.desktop.wm.preferences titlebar-font "'Ubuntu Sans Bold 11'"
  gset org.gnome.desktop.wm.preferences titlebar-uses-system-font false
  gset org.gnome.desktop.wm.preferences action-double-click-titlebar "'toggle-maximize'"
  gset org.gnome.desktop.wm.preferences action-middle-click-titlebar "'lower'"
  gset org.gnome.desktop.wm.preferences focus-mode "'click'"
  gset org.gnome.desktop.wm.preferences num-workspaces 4

  # --- Thème du shell ------------------------------------------------------
  dconf_set /org/gnome/shell/extensions/user-theme/name "'MacTahoe-Dark'"
}

settings_desktop() {
  # Fond et écran de verrouillage : mêmes options que le profil de référence.
  # Les images elles-mêmes sont posées par lib/wallpaper.sh.
  local schema
  for schema in org.gnome.desktop.background org.gnome.desktop.screensaver; do
    gset "$schema" picture-options "'zoom'"
    gset "$schema" color-shading-type "'solid'"
    gset "$schema" primary-color "'#000000000000'"
    gset "$schema" secondary-color "'#000000000000'"
  done

  gset org.gnome.desktop.screensaver lock-enabled true
  gset org.gnome.desktop.screensaver lock-delay 0
  gset org.gnome.desktop.screensaver ubuntu-lock-on-suspend true
}

settings_shortcuts() {
  # Libère Super+Espace pour ULauncher (une seule disposition clavier).
  gset org.gnome.desktop.wm.keybindings switch-input-source "[]"
  gset org.gnome.desktop.wm.keybindings switch-input-source-backward "[]"
}

settings_blur() {
  local mode="$1"
  local schemadir="$EXT_DIR/blur-my-shell@aunetx/schemas"

  if [[ ! -d "$schemadir" ]]; then
    warn "Schémas Blur my Shell absents : réglage du flou ignoré."
    return 0
  fi

  local s=org.gnome.shell.extensions.blur-my-shell
  gset_schema "$schemadir" "$s" brightness 0.6
  gset_schema "$schemadir" "$s" sigma 30
  gset_schema "$schemadir" "$s" power-saver true

  # Fenêtres d'application.
  gset_schema "$schemadir" "$s.applications" blur true
  gset_schema "$schemadir" "$s.applications" enable-all true
  gset_schema "$schemadir" "$s.applications" brightness 1.0
  gset_schema "$schemadir" "$s.applications" opacity 255
  gset_schema "$schemadir" "$s.applications" dynamic-opacity false
  gset_schema "$schemadir" "$s.applications" sigma 14
  gset_schema "$schemadir" "$s.applications" static-blur false
  gset_schema "$schemadir" "$s.applications" blur-menus true
  gset_schema "$schemadir" "$s.applications" blur-on-overview false
  gset_schema "$schemadir" "$s.applications" blacklist "['Plank', 'com.desktop.ding', 'Conky']"

  # Panneau supérieur : Liquid Glass.
  gset_schema "$schemadir" "$s.panel" blur true
  gset_schema "$schemadir" "$s.panel" override-background true
  gset_schema "$schemadir" "$s.panel" override-background-dynamically true
  gset_schema "$schemadir" "$s.panel" override-background-dynamically-mode 1
  gset_schema "$schemadir" "$s.panel" pipeline "'pipeline_default'"
  gset_schema "$schemadir" "$s.panel" pipeline-auto-mode true
  gset_schema "$schemadir" "$s.panel" pipeline-dark "'pipeline_liquid_glass'"
  gset_schema "$schemadir" "$s.panel" pipeline-light "'pipeline_liquid_glass'"
  gset_schema "$schemadir" "$s.panel" static-blur false
  gset_schema "$schemadir" "$s.panel" style-panel 0

  # Menus, notifications, OSD : Liquid Glass également.
  gset_schema "$schemadir" "$s.popup" blur true
  gset_schema "$schemadir" "$s.popup" pipeline "'pipeline_default'"
  gset_schema "$schemadir" "$s.popup" pipeline-auto-mode true
  gset_schema "$schemadir" "$s.popup" pipeline-dark "'pipeline_liquid_glass'"
  gset_schema "$schemadir" "$s.popup" pipeline-light "'pipeline_default_light'"
  gset_schema "$schemadir" "$s.popup" style-popup 0
  gset_schema "$schemadir" "$s.popup" screenshot-corner-radius 36

  if [[ "$mode" == "leger" ]]; then
    gset_schema "$schemadir" "$s.applications" blur false
    gset_schema "$schemadir" "$s" sigma 16
    info "Mode léger : flou des applications désactivé."
  fi
}

settings_dock() {
  local schemadir="$EXT_DIR/dash2dock-lite@icedman.github.com/schemas"

  if [[ ! -d "$schemadir" ]]; then
    warn "Schémas Dash2Dock absents : réglage du dock ignoré."
    return 0
  fi

  local s=org.gnome.shell.extensions.dash2dock-lite
  gset_schema "$schemadir" "$s" dock-location 0
  gset_schema "$schemadir" "$s" preferred-monitor 0

  # Dock masquable, révélé par le bord de l'écran.
  gset_schema "$schemadir" "$s" autohide-dash true
  gset_schema "$schemadir" "$s" autohide-dodge true
  gset_schema "$schemadir" "$s" autohide-speed 0.5
  gset_schema "$schemadir" "$s" pressure-sense false
  gset_schema "$schemadir" "$s" scroll-sensitivity 0.4

  # Apparence flottante et arrondie.
  gset_schema "$schemadir" "$s" panel-mode false
  gset_schema "$schemadir" "$s" dock-padding 0.5
  gset_schema "$schemadir" "$s" icon-spacing 0.5
  gset_schema "$schemadir" "$s" icon-border-radius 3.0
  gset_schema "$schemadir" "$s" border-radius 3.0
  gset_schema "$schemadir" "$s" items-pullout-angle 0.5
  gset_schema "$schemadir" "$s" shrink-icons true

  # Flou et animations.
  gset_schema "$schemadir" "$s" blur-background true
  gset_schema "$schemadir" "$s" disable-blur-at-overview true
  gset_schema "$schemadir" "$s" animation-bounce-height 0.75
  gset_schema "$schemadir" "$s" animation-magnify 0.3
  gset_schema "$schemadir" "$s" animation-rise 0.25
  gset_schema "$schemadir" "$s" animation-spread 0.75

  # Indispensable : sans ça, Magic Lamp cherche l'icône au mauvais endroit.
  gset_schema "$schemadir" "$s" lamp-app-animation true
}

settings_gtk4() {
  local src="$PAYLOAD_DIR/gtk-4.0"
  local dest="$HOME/.config/gtk-4.0"

  if [[ ! -d "$src" ]]; then
    warn "Overrides GTK4 absents du payload : étape ignorée."
    return 0
  fi

  if [[ -d "$dest" && ! -d "$dest.tahoe-backup" ]]; then
    run cp -a "$dest" "$dest.tahoe-backup"
  fi
  run mkdir -p "$dest"
  run cp -a "$src/." "$dest/"
  run touch "$dest/.tahoe-kit"

  # Liens relatifs : le payload est partagé entre utilisateurs et machines.
  if (( ! DRY_RUN )) && [[ -f "$dest/gtk-Dark.css" ]]; then
    ln -sfn gtk-Dark.css "$dest/gtk.css"
    ln -sfn gtk-Dark.css "$dest/gtk-dark.css"
  fi
}

# --- Raccourci ULauncher (Super+Espace) -----------------------------------
ulauncher_shortcut() {
  local base="org.gnome.settings-daemon.plugins.media-keys"
  local path="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ulauncher/"
  local current entry joined out=() found=0

  current="$(gsettings get "$base" custom-keybindings 2>/dev/null || true)"
  [[ -n "$current" ]] || current="@as []"

  if [[ "$current" != "@as []" ]]; then
    while IFS= read -r entry; do
      entry="${entry//\'/}"
      [[ -n "$entry" ]] || continue
      out+=("'$entry'")
      [[ "$entry" == "$path" ]] && found=1
    done < <(grep -o "'[^']*'" <<<"$current" || true)
  fi

  (( found )) || out+=("'$path'")

  printf -v joined '%s, ' "${out[@]}"
  joined="${joined%, }"
  gset "$base" custom-keybindings "[$joined]"

  dconf_set "${path}name" "'ULauncher'"
  dconf_set "${path}binding" "'<Super>space'"
  dconf_set "${path}command" "'ulauncher-toggle'"
}

ulauncher_shortcut_remove() {
  local base="org.gnome.settings-daemon.plugins.media-keys"
  local path="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ulauncher/"
  local current entry joined out=()

  current="$(gsettings get "$base" custom-keybindings 2>/dev/null || true)"
  [[ -n "$current" ]] || return 0
  [[ "$current" == *"$path"* ]] || return 0

  while IFS= read -r entry; do
    entry="${entry//\'/}"
    [[ -n "$entry" ]] || continue
    [[ "$entry" == "$path" ]] && continue
    out+=("'$entry'")
  done < <(grep -o "'[^']*'" <<<"$current" || true)

  if (( ${#out[@]} == 0 )); then
    gset "$base" custom-keybindings "@as []"
  else
    printf -v joined '%s, ' "${out[@]}"
    joined="${joined%, }"
    gset "$base" custom-keybindings "[$joined]"
  fi

  dconf_reset "$path"
}

ulauncher_setup() {
  if ! have_cmd ulauncher; then
    local deb
    deb="$(find "$PAYLOAD_DIR" -maxdepth 3 -name 'ulauncher*.deb' -print -quit 2>/dev/null)"
    if [[ -n "$deb" ]]; then
      info "Installation d'ULauncher…"
      state_set ulauncher_installed 1
      run_sudo apt-get install -y "$deb"
    else
      warn "ULauncher absent et aucun .deb dans le payload : étape ignorée."
      return 0
    fi
  fi

  if [[ -d "$PAYLOAD_DIR/ulauncher/themes" ]] && compgen -G "$PAYLOAD_DIR/ulauncher/themes/*" >/dev/null 2>&1; then
    run mkdir -p "$HOME/.config/ulauncher/user-themes"
    run cp -a "$PAYLOAD_DIR/ulauncher/themes/." "$HOME/.config/ulauncher/user-themes/"
  else
    local repo="$CACHE_DIR/src/ulauncher-liquid-glass"
    ensure_repo "$REPO_ULAUNCHER_LG" "$REF_ULAUNCHER_LG" "$repo"
    if (( DRY_RUN )); then
      printf '%s\n' "${C_DIM}[dry-run]${C_RESET} (cd $repo && ./install.sh)"
    else
      ( cd "$repo" && ./install.sh )
    fi
  fi

  local cfg="$HOME/.config/ulauncher/settings.json"
  backup_path "$cfg"
  if (( ! DRY_RUN )) && [[ -f "$cfg" ]] && have_cmd jq; then
    local tmp
    tmp="$(mktemp)"
    jq '."theme-name" = "liquid-glass-dark"' "$cfg" >"$tmp" && mv "$tmp" "$cfg"
  fi

  local autostart="$HOME/.config/autostart/ulauncher.desktop"
  backup_path "$autostart"
  if (( ! DRY_RUN )); then
    mkdir -p "$(dirname "$autostart")"
    cat >"$autostart" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=ULauncher
Exec=ulauncher --hide-window
X-GNOME-Autostart-enabled=true
DESKTOP
  fi

  ulauncher_shortcut

  if (( ! DRY_RUN )) && ! pgrep -x ulauncher >/dev/null 2>&1; then
    ulauncher --hide-window >/dev/null 2>&1 &
  fi

  ok "ULauncher + Liquid Glass configurés."
}

firefox_setup() {
  local src="$PAYLOAD_DIR/firefox/chrome"

  if [[ ! -d "$src" ]]; then
    warn "Thème Firefox absent du payload : étape ignorée."
    return 0
  fi

  local -a profiles=()
  local base profile
  for base in "$HOME/snap/firefox/common/.mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [[ -d "$base" ]] || continue
    while IFS= read -r profile; do
      profiles+=("$profile")
    done < <(find "$base" -maxdepth 1 -type d -name '*.default*' 2>/dev/null)
  done

  if (( ${#profiles[@]} == 0 )); then
    warn "Aucun profil Firefox trouvé : étape ignorée."
    return 0
  fi

  for profile in "${profiles[@]}"; do
    backup_path "$profile/chrome"
    backup_path "$profile/prefs.js"
    run mkdir -p "$profile/chrome"
    run cp -a "$src/." "$profile/chrome/"
    run touch "$profile/.tahoe-kit-firefox"
    if (( ! DRY_RUN )) && ! grep -q 'legacyUserProfileCustomizations' "$profile/prefs.js" 2>/dev/null; then
      printf 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);\n' >>"$profile/prefs.js"
    fi
    ok "Thème Firefox appliqué : $(basename "$profile")"
  done
}
