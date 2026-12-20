#!/usr/bin/env bash
set -euo pipefail

version=${1:?Использование: bash pipeline.sh <версия>}
scripts=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
export DEPLOY_DIR=${DEPLOY_DIR:-deploy}

printf 'Публикация %s\n' "$version"
bash "$scripts/publish.sh" "$version"
printf 'Деплой\n'
bash "$scripts/deploy.sh"
actual=$(cat "$DEPLOY_DIR/VERSION")
if [[ "$actual" != "$version" ]]; then
  printf 'Ожидалась версия %s, развёрнута %s\n' "$version" "$actual" >&2
  exit 1
fi
printf 'В продуктиве версия %s\n' "$actual"
