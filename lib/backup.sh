#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — sauvegarde ciblée du profil avant modification
#
# On ne sauvegarde que ce que le kit touche réellement : chaque appel à
# gset/gset_schema/dconf_set passe par ces fonctions, et les fichiers/dossiers
# (Firefox, ULauncher, GTK4) sont enregistrés explicitement.
#
# Manifeste TSV dans $CONFIG_DIR/backup/ :
#   gsetting        schema          key          rel
#   gsetting-schema schemadir       schema       key       rel
#   dconf           path            rel
#   path            path            rel
#   missing         path            -

BACKUP_DIR="${BACKUP_DIR:-$CONFIG_DIR/backup}"
BACKUP_ACTIVE="${BACKUP_ACTIVE:-0}"

_backup_safe() {
  printf '%s' "$1" | tr '/: ' '___' | tr -cd '[:alnum:]_.@-'
}

backup_exists() {
  [[ -f "$BACKUP_DIR/manifest.tsv" ]]
}

backup_activate() {
  BACKUP_ACTIVE=1
}

backup_deactivate() {
  BACKUP_ACTIVE=0
}

_backup_manifest_has() {
  local type="$1" id="$2"
  [[ -f "$BACKUP_DIR/manifest.tsv" ]] || return 1
  case "$type" in
    gsetting)
      awk -F'\t' -v t="$type" -v i="$id" \
        '$1 == t && ($2 ":" $3) == i { found = 1 } END { exit !found }' \
        "$BACKUP_DIR/manifest.tsv" ;;
    gsetting-schema)
      awk -F'\t' -v t="$type" -v i="$id" \
        '$1 == t && ($3 ":" $4) == i { found = 1 } END { exit !found }' \
        "$BACKUP_DIR/manifest.tsv" ;;
    *)
      awk -F'\t' -v t="$type" -v i="$id" \
        '$1 == t && $2 == i { found = 1 } END { exit !found }' \
        "$BACKUP_DIR/manifest.tsv" ;;
  esac
}

backup_gsetting() {
  local schema="$1" key="$2" id="$1:$2" rel
  (( BACKUP_ACTIVE )) || return 0
  (( DRY_RUN )) && return 0
  _backup_manifest_has gsetting "$id" && return 0

  mkdir -p "$BACKUP_DIR/gsettings"
  rel="gsettings/$(_backup_safe "$id").value"
  gsettings get "$schema" "$key" >"$BACKUP_DIR/$rel" 2>/dev/null || : >"$BACKUP_DIR/$rel"
  printf 'gsetting\t%s\t%s\t%s\n' "$schema" "$key" "$rel" >>"$BACKUP_DIR/manifest.tsv"
}

backup_gsetting_schema() {
  local schemadir="$1" schema="$2" key="$3" id="$2:$3" rel
  (( BACKUP_ACTIVE )) || return 0
  (( DRY_RUN )) && return 0
  _backup_manifest_has gsetting-schema "$id" && return 0

  mkdir -p "$BACKUP_DIR/gsettings"
  rel="gsettings/$(_backup_safe "$id").value"
  gsettings --schemadir "$schemadir" get "$schema" "$key" \
    >"$BACKUP_DIR/$rel" 2>/dev/null || : >"$BACKUP_DIR/$rel"
  printf 'gsetting-schema\t%s\t%s\t%s\t%s\n' "$schemadir" "$schema" "$key" "$rel" \
    >>"$BACKUP_DIR/manifest.tsv"
}

backup_dconf() {
  local path="$1" rel
  (( BACKUP_ACTIVE )) || return 0
  (( DRY_RUN )) && return 0
  _backup_manifest_has dconf "$path" && return 0

  mkdir -p "$BACKUP_DIR/dconf"
  rel="dconf/$(_backup_safe "$path").value"
  dconf read "$path" >"$BACKUP_DIR/$rel" 2>/dev/null || : >"$BACKUP_DIR/$rel"
  printf 'dconf\t%s\t%s\n' "$path" "$rel" >>"$BACKUP_DIR/manifest.tsv"
}

# Sauvegarde un fichier ou un dossier. S'il est absent, on note son absence :
# la restauration le supprimera si le kit l'a créé entre-temps.
backup_path() {
  local path="$1" rel dest
  (( BACKUP_ACTIVE )) || return 0
  (( DRY_RUN )) && return 0
  _backup_manifest_has path "$path" && return 0
  _backup_manifest_has missing "$path" && return 0

  if [[ ! -e "$path" ]]; then
    printf 'missing\t%s\t-\n' "$path" >>"$BACKUP_DIR/manifest.tsv"
    return 0
  fi

  mkdir -p "$BACKUP_DIR/files"
  rel="files/$(_backup_safe "$path")"
  dest="$BACKUP_DIR/$rel"
  rm -rf "$dest"
  cp -a "$path" "$dest"
  printf 'path\t%s\t%s\n' "$path" "$rel" >>"$BACKUP_DIR/manifest.tsv"
}

backup_extensions_state() {
  (( BACKUP_ACTIVE )) || return 0
  (( DRY_RUN )) && return 0
  [[ -f "$BACKUP_DIR/extensions.enabled" ]] && return 0
  mkdir -p "$BACKUP_DIR"
  gnome-extensions list --enabled >"$BACKUP_DIR/extensions.enabled" 2>/dev/null \
    || : >"$BACKUP_DIR/extensions.enabled"
}

restore_backup() {
  backup_exists || return 1

  local type a b c d value restored=0
  while IFS=$'\t' read -r type a b c d; do
    case "$type" in
      gsetting)
        value="$(cat "$BACKUP_DIR/$c" 2>/dev/null || true)"
        run gsettings set "$a" "$b" "$value" || warn "Restauration impossible : $a $b"
        restored=$((restored + 1))
        ;;
      gsetting-schema)
        value="$(cat "$BACKUP_DIR/$d" 2>/dev/null || true)"
        run gsettings --schemadir "$a" set "$b" "$c" "$value" \
          || warn "Restauration impossible : $b $c"
        restored=$((restored + 1))
        ;;
      dconf)
        value="$(cat "$BACKUP_DIR/$b" 2>/dev/null || true)"
        if [[ -n "$value" ]]; then
          run dconf write "$a" "$value" || warn "Restauration impossible : $a"
        else
          run dconf reset -f "$a" 2>/dev/null || true
        fi
        restored=$((restored + 1))
        ;;
      path)
        run rm -rf "$a" || true
        run mkdir -p "$(dirname "$a")" || true
        run cp -a "$BACKUP_DIR/$b" "$a" || warn "Restauration impossible : $a"
        restored=$((restored + 1))
        ;;
      missing)
        run rm -rf "$a" || true
        ;;
    esac
  done <"$BACKUP_DIR/manifest.tsv"

  if [[ -f "$BACKUP_DIR/extensions.enabled" ]]; then
    local e
    for e in "${KIT_EXTENSIONS[@]}" "${CONFLICT_EXTENSIONS[@]}"; do
      if grep -qxF "$e" "$BACKUP_DIR/extensions.enabled"; then
        run gnome-extensions enable "$e" >/dev/null 2>&1 || true
      else
        run gnome-extensions disable "$e" >/dev/null 2>&1 || true
      fi
    done
  fi

  printf '%s\n' "$restored" >"$BACKUP_DIR/.restored"
  return 0
}

backup_summary() {
  if ! backup_exists; then
    printf 'aucune sauvegarde\n'
    return 0
  fi
  printf '%s entrée(s) dans %s\n' "$(wc -l <"$BACKUP_DIR/manifest.tsv")" "$BACKUP_DIR"
}
