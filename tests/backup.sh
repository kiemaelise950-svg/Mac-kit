#!/usr/bin/env bash
# Test unitaire de la sauvegarde ciblée, sans GNOME ni gsettings réels.
# Les commandes gsettings/dconf/gnome-extensions sont remplacées par des mocks.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export MOCK_STATE="$TMP/mock"
export HOME="$TMP/home"
export XDG_STATE_HOME="$TMP/state"
export XDG_CACHE_HOME="$TMP/cache"
export XDG_DATA_HOME="$TMP/data"
mkdir -p "$MOCK_STATE/gsettings" "$MOCK_STATE/dconf" "$MOCK_STATE/bin" \
  "$HOME" "$XDG_STATE_HOME" "$XDG_CACHE_HOME" "$XDG_DATA_HOME"

cat >"$MOCK_STATE/bin/gsettings" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
args=("$@")
if [[ ${args[0]:-} == --schemadir ]]; then args=("${args[@]:2}"); fi
cmd=${args[0]:-}; schema=${args[1]:-}; key=${args[2]:-}; val=${args[3]:-}
file="$MOCK_STATE/gsettings/$schema:$key"
case "$cmd" in
  get)
    if [[ -f "$file" ]]; then cat "$file"; else
      case "$key" in
        custom-keybindings) printf '@as []\n' ;;
        *) printf "''\n" ;;
      esac
    fi ;;
  set) printf '%s\n' "$val" >"$file" ;;
  *) exit 2 ;;
esac
EOF

cat >"$MOCK_STATE/bin/dconf" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
cmd=${1:-}; shift || true
case "$cmd" in
  read)
    file="$MOCK_STATE/dconf/$(printf '%s' "$1" | tr '/' '_')"
    [[ -f "$file" ]] && cat "$file" || true ;;
  write)
    file="$MOCK_STATE/dconf/$(printf '%s' "$1" | tr '/' '_')"
    printf '%s\n' "$2" >"$file" ;;
  reset)
    [[ ${1:-} == -f ]] && shift
    rm -f "$MOCK_STATE/dconf/$(printf '%s' "$1" | tr '/' '_')"* ;;
esac
EOF

cat >"$MOCK_STATE/bin/gnome-extensions" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
cmd=${1:-}; shift || true
file="$MOCK_STATE/extensions.enabled"
touch "$file"
case "$cmd" in
  list) cat "$file" ;;
  enable) grep -qxF "$1" "$file" || echo "$1" >>"$file" ;;
  disable) grep -vxF "$1" "$file" >"$file.tmp" || true; mv "$file.tmp" "$file" ;;
esac
EOF

chmod +x "$MOCK_STATE/bin/"*
export PATH="$MOCK_STATE/bin:$PATH"

export STATE_DIR="$XDG_STATE_HOME/tahoe-kit"
export CONFIG_DIR="$XDG_DATA_HOME/tahoe-kit"
export BACKUP_DIR="$CONFIG_DIR/backup"
export EXT_DIR="$TMP/ext"
export PAYLOAD_DIR="$TMP/payload"
export MODE=normal
export DRY_RUN=0
export C_RESET='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE='' C_MAGENTA='' C_CYAN='' C_BOLD=''
mkdir -p "$STATE_DIR" "$CONFIG_DIR"

# Payload GTK4 minimal, pour éviter de dépendre du vrai payload en CI.
mkdir -p "$PAYLOAD_DIR/gtk-4.0"
printf 'dark\n' >"$PAYLOAD_DIR/gtk-4.0/gtk-Dark.css"
printf 'light\n' >"$PAYLOAD_DIR/gtk-4.0/gtk-Light.css"
ln -s gtk-Dark.css "$PAYLOAD_DIR/gtk-4.0/gtk.css"
ln -s gtk-Dark.css "$PAYLOAD_DIR/gtk-4.0/gtk-dark.css"

# shellcheck source=../lib/common.sh
source "$ROOT/lib/common.sh"
# shellcheck source=../lib/backup.sh
source "$ROOT/lib/backup.sh"
# shellcheck source=../lib/settings.sh
source "$ROOT/lib/settings.sh"
# shellcheck source=../lib/uninstall.sh
source "$ROOT/lib/uninstall.sh"

# --- Valeurs d'origine -----------------------------------------------------
printf "'Yaru-dark'\n" >"$MOCK_STATE/gsettings/org.gnome.desktop.interface:gtk-theme"
printf "'Yaru'\n" >"$MOCK_STATE/gsettings/org.gnome.desktop.interface:icon-theme"
printf "1.0\n" >"$MOCK_STATE/gsettings/org.gnome.desktop.interface:text-scaling-factor"
printf "'appmenu:minimize,maximize,close'\n" >"$MOCK_STATE/gsettings/org.gnome.desktop.wm.preferences:button-layout"
printf "'file:///usr/share/backgrounds/ubuntu-wallpaper-d.png'\n" >"$MOCK_STATE/gsettings/org.gnome.desktop.background:picture-uri"
printf "'Yaru-dark'\n" >"$MOCK_STATE/dconf/_org_gnome_shell_extensions_user-theme_name"
printf 'ubuntu-dock@ubuntu.com\n' >"$MOCK_STATE/extensions.enabled"
printf '0.9\n' >"$MOCK_STATE/gsettings/org.gnome.shell.extensions.blur-my-shell:brightness"

mkdir -p "$HOME/.config/gtk-4.0"
printf 'original-gtk4\n' >"$HOME/.config/gtk-4.0/gtk.css"

mkdir -p "$EXT_DIR/blur-my-shell@aunetx/schemas" \
  "$EXT_DIR/dash2dock-lite@icedman.github.com/schemas"

# --- Sauvegarde + application ---------------------------------------------
backup_activate
settings_apply normal

[[ -f "$BACKUP_DIR/manifest.tsv" ]]
grep -q $'^gsetting\t' "$BACKUP_DIR/manifest.tsv"
grep -q $'^gsetting-schema\t' "$BACKUP_DIR/manifest.tsv"
grep -q $'^dconf\t' "$BACKUP_DIR/manifest.tsv"
[[ -f "$HOME/.config/gtk-4.0/.tahoe-kit" ]]
[[ "$(readlink "$HOME/.config/gtk-4.0/gtk.css")" == "gtk-Dark.css" ]]

# Une seconde application ne doit pas écraser la sauvegarde d'origine.
count_before="$(wc -l <"$BACKUP_DIR/manifest.tsv")"
settings_apply normal
count_after="$(wc -l <"$BACKUP_DIR/manifest.tsv")"
[[ "$count_before" == "$count_after" ]]

# Changement utilisateur après installation : la restauration doit revenir à
# l'état d'avant le kit.
printf "'Adwaita'\n" >"$MOCK_STATE/gsettings/org.gnome.desktop.interface:gtk-theme"

restore_backup
restore_gtk4
[[ "$(cat "$MOCK_STATE/gsettings/org.gnome.desktop.interface:gtk-theme")" == "'Yaru-dark'" ]]
[[ "$(cat "$MOCK_STATE/gsettings/org.gnome.desktop.interface:icon-theme")" == "'Yaru'" ]]
[[ "$(cat "$MOCK_STATE/gsettings/org.gnome.desktop.interface:text-scaling-factor")" == "1.0" ]]
[[ "$(cat "$MOCK_STATE/gsettings/org.gnome.shell.extensions.blur-my-shell:brightness")" == "0.9" ]]
[[ "$(cat "$MOCK_STATE/dconf/_org_gnome_shell_extensions_user-theme_name")" == "'Yaru-dark'" ]]
grep -qxF 'ubuntu-dock@ubuntu.com' "$MOCK_STATE/extensions.enabled"
[[ "$(cat "$HOME/.config/gtk-4.0/gtk.css")" == "original-gtk4" ]]

# --- Dry-run : aucune écriture de sauvegarde ------------------------------
backup_deactivate
rm -rf "$BACKUP_DIR"
DRY_RUN=1
backup_activate
settings_apply normal >/dev/null 2>&1
[[ ! -f "$BACKUP_DIR/manifest.tsv" ]]

printf '✓ Sauvegarde/restauration OK\n'
