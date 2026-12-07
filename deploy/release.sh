#!/usr/bin/env bash
# Сборка образа docker-exporter, загрузка в registry узла мониторинга и
# обновление экспортера на узлах (роль docker_exporter в ansible). Запуск —
# make -C deploy release (LIMIT=controlplane — только часть узлов). Адрес registry,
# пользователь, пароль (REGISTRY, REGISTRY_USER, REGISTRY_PASSWORD) и путь к
# ansible (ANSIBLE_DIR) — в Makefile.
#
# Тег: время сборки и коммит. Собирается только закоммиченное состояние
set -euo pipefail

: "${REGISTRY:?не задан REGISTRY}" "${REGISTRY_USER:?не задан REGISTRY_USER}"
: "${REGISTRY_PASSWORD:?не задан пароль registry (registry_login_password в ansible local.yml)}"
ANSIBLE_DIR=$(realpath "${ANSIBLE_DIR:-../ansible}")
# Цель ansible/Makefile: deploy-remote — прогон на узле мониторинга, deploy — с этой машины
ANSIBLE_DEPLOY=${ANSIBLE_DEPLOY:-deploy-remote}
LIMIT=${LIMIT:-monitoring:controlplane}

cd "$(dirname "$0")/.."
log() { echo "[release] $*"; }
fail() { log "ОШИБКА: $*" >&2; exit 1; }

[[ -d $ANSIBLE_DIR ]] || fail "нет каталога ansible: $ANSIBLE_DIR"
[[ -z $(git status --porcelain) ]] || fail "есть незакоммиченные изменения"
COMMIT=$(git rev-parse --short HEAD)
BRANCH=$(git branch --show-current)
BRANCH=${BRANCH:-detached}

# Тег: t-1793000000-fe9cf95-master; только [A-Za-z0-9_.-], до 128 символов
TAG=$(tr -c 'A-Za-z0-9_.\n-' '-' <<<"t-$(date +%s)-$COMMIT-$BRANCH")
TAG=${TAG:0:128}
IMAGE=$REGISTRY/docker-exporter:$TAG
# latest — для первого деплоя нового узла (роль берёт его, пока на узле нет версии)
LATEST=$REGISTRY/docker-exporter:latest
log "образ: $IMAGE"

# --load: сборщик buildx с драйвером docker-container без него оставит образ у себя
docker buildx build --load --platform linux/amd64 -f deploy/Dockerfile \
  --build-arg GIT_COMMIT="$(git rev-parse HEAD)" -t "$IMAGE" -t "$LATEST" .

log "загрузка в $REGISTRY"
docker login "$REGISTRY" -u "$REGISTRY_USER" --password-stdin <<<"$REGISTRY_PASSWORD"
docker push "$IMAGE"
docker push "$LATEST"
docker image rm "$IMAGE" "$LATEST" >/dev/null

log "обновление узлов: $LIMIT"
make -C "$ANSIBLE_DIR" "$ANSIBLE_DEPLOY" LIMIT="$LIMIT" \
  ARGS="--tags docker_exporter -e docker_exporter_release_version=$TAG"
log "готово: $TAG"
