#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — interface terminal (menus numérotés)

ui_header() {
  printf '\n%s═══ %s ═══%s\n' "$C_CYAN" "$1" "$C_RESET"
  if [[ -n "${2:-}" ]]; then
    printf '%s%s%s\n' "$C_DIM" "$2" "$C_RESET"
  fi
  printf '\n'
}

ui_step() {
  printf '\n%s[%s]%s %s\n' "$C_MAGENTA" "$1" "$C_RESET" "$2"
}

ui_rule() {
  printf '%s────────────────────────────────────────────────────────────%s\n' "$C_DIM" "$C_RESET"
}

ui_kv() {
  printf '  %-22s %s\n' "$1" "$2"
}

# Affiche un menu numéroté sur stderr et renvoie le numéro choisi sur stdout.
# Usage : choix="$(ask_choice "Question" 1 "Option A" "Option B")"
ask_choice() {
  local prompt="$1" def="$2"
  shift 2
  local -a opts=("$@")
  local i ans
  {
    printf '\n%s\n' "$prompt"
    for i in "${!opts[@]}"; do
      printf '  %s%d)%s %s\n' "$C_BOLD" "$((i + 1))" "$C_RESET" "${opts[$i]}"
    done
  } >&2

  while :; do
    printf '%s>%s ' "$C_CYAN" "$C_RESET" >&2
    read -r ans || exit 130
    ans="${ans:-$def}"
    if [[ "$ans" =~ ^[0-9]+$ ]] && (( ans >= 1 && ans <= ${#opts[@]} )); then
      printf '%s\n' "$ans"
      return 0
    fi
    warn "Choix invalide : entre 1 et ${#opts[@]}."
  done
}

# Oui/non. Retourne 0 pour oui, 1 pour non.
ask_yesno() {
  local prompt="$1" def="${2:-o}" ans hint="o/N"
  [[ "$def" == "o" ]] && hint="O/n"
  while :; do
    printf '%s [%s] ' "$prompt" "$hint" >&2
    read -r ans || exit 130
    ans="${ans:-$def}"
    case "${ans,,}" in
      o | oui | y | yes) return 0 ;;
      n | non | no) return 1 ;;
    esac
    warn "Réponds par o (oui) ou n (non)."
  done
}
