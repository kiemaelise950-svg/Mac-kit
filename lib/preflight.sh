#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2034  # PF_* sont consommés par bin/tahoe et les autres modules.
# Tahoe Kit — vérifications système (préflight)

PF_ERRORS=()
PF_WARNINGS=()
PF_OS_ID=""
PF_OS_VER=""
PF_OS_NAME=""
PF_GNOME_VER=""
PF_SESSION=""
PF_DISK_GB=0
PF_RAM_MB=0
PF_RAM_GB=0
PF_GPU=""
PF_NET=0
PF_SOFTWARE_GL=0
PF_LIGHT_RECOMMENDED=0
PF_DONE=0
IGNORE_OS="${IGNORE_OS:-0}"

pf_os_field() {
  local key="$1"
  awk -F= -v k="$key" '
    $1 == k {
      sub(/^[^=]*=/, "")
      gsub(/^"|"$/, "")
      print
      exit
    }
  ' /etc/os-release
}

pf_check_root() {
  (( EUID != 0 )) || PF_ERRORS+=("Ne pas lancer ce script en root (sudo est utilisé uniquement là où c'est nécessaire).")
}

pf_check_os() {
  if [[ ! -r /etc/os-release ]]; then
    PF_ERRORS+=("Fichier /etc/os-release introuvable.")
    return 0
  fi
  PF_OS_ID="$(pf_os_field ID)"
  PF_OS_VER="$(pf_os_field VERSION_ID)"
  PF_OS_NAME="$(pf_os_field PRETTY_NAME)"

  if [[ "$PF_OS_ID" != "ubuntu" ]]; then
    PF_ERRORS+=("Système non supporté : ${PF_OS_NAME:-inconnu} (Ubuntu requis).")
  elif [[ "$PF_OS_VER" != "26.04" ]]; then
    if (( IGNORE_OS )); then
      PF_WARNINGS+=("Ubuntu $PF_OS_VER détecté ; la v1 cible 26.04 (poursuite forcée).")
    else
      PF_ERRORS+=("Ubuntu $PF_OS_VER détecté ; la v1 cible uniquement 26.04.")
    fi
  fi
}

pf_check_gnome() {
  if have_cmd gnome-shell; then
    PF_GNOME_VER="$(gnome-shell --version 2>/dev/null | grep -oE '[0-9]+' | sed -n '1p')"
  fi
  PF_SESSION="${XDG_SESSION_TYPE:-inconnu}"

  if [[ -z "$PF_GNOME_VER" ]]; then
    PF_ERRORS+=("GNOME Shell introuvable.")
  elif (( PF_GNOME_VER < 50 )); then
    if (( IGNORE_OS )); then
      PF_WARNINGS+=("GNOME $PF_GNOME_VER détecté ; GNOME 50 attendu.")
    else
      PF_ERRORS+=("GNOME $PF_GNOME_VER détecté ; GNOME 50 requis.")
    fi
  fi

  if [[ "$PF_SESSION" != "wayland" ]]; then
    PF_WARNINGS+=("Session $PF_SESSION détectée : le rendu a été validé sous Wayland.")
  fi
}

pf_check_disk() {
  PF_DISK_GB="$(df -Pk "$HOME" | awk 'NR == 2 { print int($4 / 1024 / 1024) }')"
  if (( PF_DISK_GB < 10 )); then
    PF_ERRORS+=("Espace disque insuffisant : ${PF_DISK_GB} Go libres (10 Go requis).")
  elif (( PF_DISK_GB < 25 )); then
    PF_WARNINGS+=("Seulement ${PF_DISK_GB} Go libres : pas de snapshot Timeshift automatique.")
  fi
}

pf_check_ram() {
  PF_RAM_MB="$(awk '/^MemTotal:/ { print int($2 / 1024) }' /proc/meminfo)"
  PF_RAM_GB="$(((PF_RAM_MB + 512) / 1024))"
  if (( PF_RAM_MB < 6144 )); then
    PF_LIGHT_RECOMMENDED=1
  else
    PF_LIGHT_RECOMMENDED=0
  fi
}

pf_check_gpu() {
  PF_GPU="inconnu"
  if have_cmd lspci; then
    PF_GPU="$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | sed -n '1p' | sed -E 's/^[^ ]+ [^:]+: //')"
    [[ -n "$PF_GPU" ]] || PF_GPU="inconnu"
  fi
  PF_SOFTWARE_GL=0
  if have_cmd glxinfo && glxinfo -B 2>/dev/null | grep -qi 'llvmpipe'; then
    PF_SOFTWARE_GL=1
  fi
}

pf_check_network() {
  if curl -fsS --max-time 8 -o /dev/null https://github.com 2>/dev/null; then
    PF_NET=1
  else
    PF_NET=0
    PF_WARNINGS+=("Pas d'accès réseau : les composants absents du payload ne pourront pas être téléchargés.")
  fi
}

pf_check_tools() {
  local t missing=()
  for t in curl git tar awk sed grep df; do
    have_cmd "$t" || missing+=("$t")
  done
  if (( ${#missing[@]} )); then
    PF_ERRORS+=("Outils manquants : ${missing[*]}")
  fi
}

pf_summary() {
  printf '%s · GNOME %s · %s · %s Go libres · %s Go RAM' \
    "${PF_OS_NAME:-Ubuntu}" "${PF_GNOME_VER:-?}" "${PF_SESSION:-?}" \
    "${PF_DISK_GB:-?}" "${PF_RAM_GB:-?}"
}

pf_print() {
  printf '\n%sSystème détecté%s\n' "$C_BOLD" "$C_RESET"
  ui_kv "Distribution" "${PF_OS_NAME:-inconnue}"
  ui_kv "GNOME Shell" "${PF_GNOME_VER:-inconnu}"
  ui_kv "Session" "${PF_SESSION:-inconnue}"
  ui_kv "Disque libre" "${PF_DISK_GB:-?} Go"
  ui_kv "Mémoire" "${PF_RAM_GB:-?} Go"
  ui_kv "GPU" "${PF_GPU:-inconnu}"
  if (( PF_NET )); then
    ui_kv "Réseau" "disponible"
  else
    ui_kv "Réseau" "indisponible"
  fi
  if (( PF_LIGHT_RECOMMENDED )); then
    ui_kv "Recommandation" "mode léger (RAM limitée)"
  fi
  echo

  local item
  for item in "${PF_ERRORS[@]}"; do err "$item"; done
  for item in "${PF_WARNINGS[@]}"; do warn "$item"; done
}

pf_run() {
  PF_ERRORS=()
  PF_WARNINGS=()
  pf_check_root
  pf_check_os
  pf_check_gnome
  pf_check_disk
  pf_check_ram
  pf_check_gpu
  pf_check_network
  pf_check_tools
  pf_print
  PF_DONE=1
  (( ${#PF_ERRORS[@]} == 0 ))
}
