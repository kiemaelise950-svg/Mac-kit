#!/usr/bin/env bash
# Soumet les pages publiques de Tahoe Kit à IndexNow (Bing, Yandex, Seznam, Naver).
#
# Usage :
#   ./scripts/indexnow.sh                      # pages FR + EN
#   ./scripts/indexnow.sh URL [URL...]         # URL personnalisées
set -Eeuo pipefail

KEY="097e1bbf25a61791dadfa80fa2b1d32e"
HOST="kiemaelise950-svg.github.io"
SITE="https://${HOST}/tahoe-kit/"
KEY_LOCATION="${SITE}${KEY}.txt"

if (( $# > 0 )); then
  urls=("$@")
else
  urls=("${SITE}" "${SITE}en/")
fi

json_urls=""
for url in "${urls[@]}"; do
  json_urls+="${json_urls:+, }\"${url}\""
done
payload=$(printf '{"host":"%s","key":"%s","keyLocation":"%s","urlList":[%s]}' \
  "$HOST" "$KEY" "$KEY_LOCATION" "$json_urls")

printf 'IndexNow : %s\n' "$payload"
curl -fsS --retry 2 -X POST "https://api.indexnow.org/indexnow" \
  -H "Content-Type: application/json; charset=utf-8" \
  -d "$payload" \
  -w 'IndexNow : HTTP %{http_code}\n'
