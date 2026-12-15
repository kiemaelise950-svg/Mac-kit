#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — écran de connexion GDM (sauvegarde + génération + restauration)

GDM_TARGET="${GDM_TARGET:-/usr/share/gnome-shell/theme/Yaru/gnome-shell-theme.gresource}"
GDM_DIR="${GDM_DIR:-$CONFIG_DIR/gdm}"

gdm_backup() {
  run mkdir -p "$GDM_DIR"

  if [[ -f "$GDM_DIR/yaru.gresource" ]]; then
    return 0
  fi

  [[ -f "$GDM_TARGET" ]] || die "GDM introuvable : $GDM_TARGET"
  info "Sauvegarde du GDM actuel…"
  run_sudo cp "$GDM_TARGET" "$GDM_DIR/yaru.gresource"
  run_sudo chown "$(id -u):$(id -g)" "$GDM_DIR/yaru.gresource"
  ok "GDM d'origine sauvegardé."
}

gdm_apply() {
  local wallpaper="${1:-}"
  local repo
  repo="$(theme_repo)"

  gdm_backup

  if (( ! DRY_RUN )) && [[ ! -d "$repo" ]]; then
    die "Dépôt du thème absent : impossible de générer le GDM."
  fi

  local -a args=(-g -nd)
  [[ -n "$wallpaper" ]] && args+=(-b "$wallpaper")

  info "Génération du thème GDM…"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run] sudo (cd $repo && ./tweaks.sh ${args[*]})"
  else
    sudo_refresh
    ( cd "$repo" && sudo ./tweaks.sh "${args[@]}" )
  fi

  run_sudo cp "$GDM_TARGET" "$GDM_DIR/mactahoe.gresource"
  run_sudo chown "$(id -u):$(id -g)" "$GDM_DIR/mactahoe.gresource"

  ok "GDM Tahoe généré (effectif au prochain redémarrage)."
}

gdm_restore() {
  if [[ ! -f "$GDM_DIR/yaru.gresource" ]]; then
    warn "Sauvegarde GDM absente : impossible de restaurer le GDM d'origine."
    return 1
  fi
  run_sudo cp "$GDM_DIR/yaru.gresource" "$GDM_TARGET"
  ok "GDM Yaru restauré (effectif au prochain redémarrage)."
}

gdm_status() {
  [[ -f "$GDM_DIR/mactahoe.gresource" ]] || return 1
  cmp -s "$GDM_TARGET" "$GDM_DIR/mactahoe.gresource"
}
