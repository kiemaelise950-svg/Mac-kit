#!/usr/bin/env bash
# shellcheck shell=bash
# Tahoe Kit — dépendances système

KIT_APT_PKGS=(
  curl
  ca-certificates
  git
  unzip
  jq
  gnome-shell-extension-manager
  gnome-tweaks
  sassc
  libglib2.0-dev-bin
  libxml2-utils
  imagemagick
)

deps_install() {
  local pkg missing=()
  for pkg in "${KIT_APT_PKGS[@]}"; do
    dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done

  if (( ${#missing[@]} == 0 )); then
    ok "Dépendances déjà installées."
    return 0
  fi

  info "Installation : ${missing[*]}"
  run_sudo apt-get update -qq
  run_sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${missing[@]}"
  ok "Dépendances installées."
}
