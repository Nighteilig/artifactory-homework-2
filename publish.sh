#!/usr/bin/env bash
set -euo pipefail

version=${1:?Использование: bash publish.sh <версия>}
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
url=${ART_URL:-http://localhost:8081/artifactory}
repo=${ART_REPO:-myapp-local}
app_path=${ART_PATH:-myapp-dz2}
source_dir=${ART_SOURCE:-myapp}

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  printf 'Неверный номер версии: %s\n' "$version" >&2
  exit 1
fi
if [[ ! -f "$source_dir/main.py" || ! -f "$source_dir/VERSION" || $(cat "$source_dir/VERSION") != "$version" ]]; then
  printf 'Нет исходников для версии %s в %s\n' "$version" "$source_dir" >&2
  exit 1
fi

archive=$(mktemp)
trap 'rm -f -- "$archive"' EXIT
name="myapp-$version.tar.gz"
tar -czf "$archive" -C "$source_dir" main.py VERSION
code=$(curl -sS -u "${ART_USER:-admin}:$PASSWORD" -o /dev/null -w '%{http_code}' \
  -T "$archive" "$url/$repo/$app_path/$version/$name")
if [[ "$code" != 201 ]]; then
  printf 'Ошибка публикации: HTTP %s\n' "$code" >&2
  exit 1
fi
printf 'Опубликовано: %s/%s/%s/%s (HTTP %s)\n' "$repo" "$app_path" "$version" "$name" "$code"
