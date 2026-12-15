#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2034
# Tahoe Kit — utilitaires communs

# --- Couleurs (désactivées si pas de terminal ou NO_COLOR) ----------------
if [[ "${TAHOE_COLOR:-0}" == "1" && -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_RED=$'\033[31m'
  C_GREEN=$'\033[32m'
  C_YELLOW=$'\033[33m'
  C_BLUE=$'\033[34m'
  C_MAGENTA=$'\033[35m'
  C_CYAN=$'\033[36m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN=''
  C_YELLOW='' C_BLUE='' C_MAGENTA='' C_CYAN=''
fi

# --- Messages -------------------------------------------------------------
log()  { printf '%s\n' "$*"; }
info() { printf '%s\n' "${C_BLUE}•${C_RESET} $*"; }
ok()   { printf '%s\n' "${C_GREEN}✓${C_RESET} $*"; }
warn() { printf '%s\n' "${C_YELLOW}!${C_RESET} $*" >&2; }
err()  { printf '%s\n' "${C_RED}✗${C_RESET} $*" >&2; }
die()  { err "$*"; exit 1; }

# --- Exécution (respecte --dry-run) --------------------------------------
run() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} $*"
    return 0
  fi
  "$@"
}

sudo_refresh() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} sudo -v"
    return 0
  fi
  sudo -v || die "sudo refusé : impossible d'appliquer les modifications système."
}

run_sudo() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run] sudo${C_RESET} $*"
    return 0
  fi
  sudo_refresh
  sudo "$@"
}

# --- Vérifications --------------------------------------------------------
have_cmd() { command -v "$1" >/dev/null 2>&1; }
need_cmd() { have_cmd "$1" || die "Commande requise absente : $1"; }

# --- État persistant ------------------------------------------------------
state_set() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} state $1=$2"
    return 0
  fi
  printf '%s\n' "$2" > "${STATE_DIR:?}/$1"
}
state_get()   { cat "${STATE_DIR:?}/$1" 2>/dev/null || true; }
state_clear() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} state clear $1"
    return 0
  fi
  rm -f "${STATE_DIR:?}/$1"
}

# --- gsettings / dconf ----------------------------------------------------
gset() {
  local schema="$1" key="$2" val="$3"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} gsettings set $schema $key $val"
    return 0
  fi
  if declare -F backup_gsetting >/dev/null; then backup_gsetting "$schema" "$key"; fi
  gsettings set "$schema" "$key" "$val"
}

gset_schema() {
  local schemadir="$1" schema="$2" key="$3" val="$4"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} gsettings --schemadir $schemadir set $schema $key $val"
    return 0
  fi
  if declare -F backup_gsetting_schema >/dev/null; then backup_gsetting_schema "$schemadir" "$schema" "$key"; fi
  gsettings --schemadir "$schemadir" set "$schema" "$key" "$val"
}

dconf_set() {
  local key="$1" val="$2"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} dconf write $key $val"
    return 0
  fi
  if declare -F backup_dconf >/dev/null; then backup_dconf "$key"; fi
  dconf write "$key" "$val"
}

dconf_reset() {
  local path="$1"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} dconf reset -f $path"
    return 0
  fi
  dconf reset -f "$path" 2>/dev/null || true
}

# --- Dépôt Git épinglé ----------------------------------------------------
ensure_repo() {
  local url="$1" ref="$2" dest="$3"
  if [[ -d "$dest/.git" ]]; then
    run git -C "$dest" fetch --quiet --tags origin || true
  else
    run mkdir -p "$(dirname "$dest")"
    run git clone --quiet "$url" "$dest"
  fi
  run git -C "$dest" checkout --quiet "$ref"
}
