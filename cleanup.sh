#!/usr/bin/env bash
set -euo pipefail

password=${ART_PASSWORD:?Задайте переменную ART_PASSWORD}
url=${ART_URL:-http://localhost:8081/artifactory}
repo=${ART_REPO:-myapp-local}
app_path=myapp-dz2

listing=$(curl -fsS -u "${ART_USER:-admin}:$password" "$url/api/storage/$repo/$app_path/")
mapfile -t versions < <(printf '%s\n' "$listing" |
  sed -nE 's/.*"uri"[[:space:]]*:[[:space:]]*"\/([0-9]+\.[0-9]+\.[0-9]+)".*/\1/p' | sort -V)

keep=2
total=${#versions[@]}
printf 'Найдено версий: %s. Лимит: %s.\n' "$total" "$keep"
if (( total <= keep )); then
  exit 0
fi
for version in "${versions[@]:0:total-keep}"; do
  curl -fsS -u "${ART_USER:-admin}:$password" -X DELETE -o /dev/null "$url/$repo/$app_path/$version/"
  printf 'Удалено: %s\n' "$version"
done
