#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — snapshot Timeshift conditionnel
#
# Le kit ne crée un snapshot que si Timeshift est réellement installé ET
# configuré (destination de sauvegarde renseignée). Une installation de
# Timeshift qui échoue renvoie 1 : le menu reprend la main sans quitter.

TIMESHIFT_CONFIGS=(
  /etc/timeshift/timeshift.json
  /etc/timeshift.json
)

snapshot_installed() {
  have_cmd timeshift
}

snapshot_configured() {
  local cfg
  for cfg in "${TIMESHIFT_CONFIGS[@]}"; do
    [[ -r "$cfg" ]] || continue
    # backup_device vide = aucune destination choisie (timeshift --setup).
    if grep -Eq '"backup_device"[[:space:]]*:[[:space:]]*"[^"]+"' "$cfg"; then
      return 0
    fi
  done
  return 1
}

snapshot_install() {
  info "Installation de Timeshift…"
  run_sudo apt-get update -qq || return 1
  run_sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq timeshift
}

snapshot_create() {
  local comment="Avant Tahoe Kit $VERSION"
  info "Création du snapshot Timeshift…"
  run_sudo timeshift --create --comments "$comment" --scripted
}

# Retourne 0 quand l'installation peut continuer, 1 seulement si Timeshift
# devait être installé et que l'installation a échoué.
snapshot_prepare() {
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} vérification de Timeshift et snapshot éventuel"
    return 0
  fi

  if (( ASSUME_YES )); then
    info "Mode --yes : snapshot Timeshift ignoré."
    return 0
  fi

  if ! snapshot_installed; then
    warn "Timeshift n'est pas installé : aucun snapshot ne sera créé."
    if ! ask_yesno "Installer Timeshift maintenant ?" o; then
      warn "Installation sans snapshot Timeshift."
      return 0
    fi

    if ! snapshot_install; then
      err "Installation de Timeshift échouée."
      return 1
    fi
    hash -r
    if ! snapshot_installed; then
      err "Timeshift reste introuvable après installation."
      return 1
    fi
  fi

  if ! snapshot_configured; then
    warn "Timeshift est installé mais aucune destination de snapshot n'est configurée."
    warn "Configure-la avec « sudo timeshift --setup », ou continue sans snapshot."
    return 0
  fi

  if ! ask_yesno "Créer un snapshot Timeshift avant l'installation ?" o; then
    warn "Installation sans snapshot Timeshift."
    return 0
  fi

  if ! snapshot_create; then
    warn "Snapshot Timeshift impossible : l'installation continue."
    return 0
  fi

  ok "Snapshot Timeshift créé."
  return 0
}
