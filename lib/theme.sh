#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — thème GTK / GNOME Shell MacTahoe

THEMES_DIR="${THEMES_DIR:-$HOME/.themes}"

theme_repo() {
  printf '%s/src/MacTahoe-gtk-theme' "$CACHE_DIR"
}

theme_install() {
  local repo
  repo="$(theme_repo)"
  ensure_repo "$REPO_MACTAHOE_GTK" "$REF_MACTAHOE_GTK" "$repo"

  # Options validées sur Ubuntu 26.04 / GNOME 50.
  local -a args=(
    -d "$THEMES_DIR"
    -n MacTahoe
    -c dark
    -t all
    -l
    --shell -i apple -p 45 -panelheight bigger --round
  )

  if (( MINIMAL )); then
    args=(
      -d "$THEMES_DIR"
      -n MacTahoe
      -c dark
      -o normal
      -t blue
      -l
      --shell -i apple -p 45 -panelheight bigger --round
    )
  fi

  info "Compilation du thème MacTahoe (patience)…"
  if (( DRY_RUN )); then
    printf '%s\n' "${C_DIM}[dry-run]${C_RESET} (cd $repo && ./install.sh ${args[*]})"
  else
    ( cd "$repo" && ./install.sh "${args[@]}" )
  fi

  if (( ! DRY_RUN )) && [[ ! -d "$THEMES_DIR/MacTahoe-Dark" ]]; then
    # Le mode minimal ne compile que la variante bleue (MacTahoe-Dark-blue).
    # Les réglages et verify.sh attendent « MacTahoe-Dark » : on crée l'alias
    # vers la variante réellement installée.
    local candidate="" dir
    for dir in "$THEMES_DIR"/MacTahoe-Dark-*; do
      [[ -d "$dir" ]] || continue
      candidate="$(basename "$dir")"
      break
    done
    if [[ -n "$candidate" ]]; then
      ln -sfn "$candidate" "$THEMES_DIR/MacTahoe-Dark"
      info "Variante $candidate installée : alias MacTahoe-Dark créé."
    else
      die "Thème MacTahoe-Dark absent après installation."
    fi
  fi

  ok "Thème MacTahoe installé dans $THEMES_DIR."
}
