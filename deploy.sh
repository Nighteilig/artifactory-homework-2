#!/usr/bin/env bash
set -euo pipefail

password=${ART_PASSWORD:?Задайте переменную ART_PASSWORD}
url=${ART_URL:-http://localhost:8081/artifactory}
repo=${ART_REPO:-myapp-local}
app_path=${ART_PATH:-myapp-dz2}
destination=${DEPLOY_DIR:-deploy}
auth=(-u "${ART_USER:-admin}:$password")

listing=$(curl -fsS "${auth[@]}" "$url/api/storage/$repo/$app_path/")
latest=$(printf '%s\n' "$listing" |
  sed -nE 's/.*"uri"[[:space:]]*:[[:space:]]*"\/([0-9]+\.[0-9]+\.[0-9]+)".*/\1/p' | sort -V | tail -n 1)
if [[ -z "$latest" ]]; then
  printf 'Нет опубликованных версий\n' >&2
  exit 1
fi
printf 'Последняя версия: %s\n' "$latest"

archive=$(mktemp)
trap 'rm -f -- "$archive"' EXIT
curl -fsS "${auth[@]}" -o "$archive" "$url/$repo/$app_path/$latest/myapp-$latest.tar.gz"
mkdir -p -- "$destination"
tar -xzf "$archive" -C "$destination" -- main.py VERSION
printf 'Развёрнута версия: %s\n' "$(cat "$destination/VERSION")"
