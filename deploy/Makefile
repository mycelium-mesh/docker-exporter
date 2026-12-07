SHELL = /usr/bin/env bash -o pipefail
.SHELLFLAGS = -ec
.DEFAULT_GOAL := help

# Наш форк kerams/docker-exporter: сборка образа для registry и выкладка через
# ansible (роль docker_exporter). Всё наше — в этом каталоге, чтобы merge из
# upstream не давал конфликтов (deploy/README.md). build.sh и Dockerfile в корне — upstream

##@ Общие

.PHONY: help
help: ## Список команд
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Образ

IMAGE_LOCAL := docker-exporter:local
PORT        ?= 9417

.PHONY: image
image: ## Собрать образ локально (docker-exporter:local)
	docker buildx build --load -f Dockerfile -t $(IMAGE_LOCAL) ..

.PHONY: run
run: image ## Запустить образ на http://localhost:$(PORT)/metrics
	docker run --rm -p 127.0.0.1:$(PORT):9417 \
	  -v /var/run/docker.sock:/var/run/docker.sock:ro $(IMAGE_LOCAL)

##@ Выкладка

export REGISTRY       := registry.m.sdesk.vip
export REGISTRY_USER  := admin
export ANSIBLE_DIR    := ../../ansible
# Цель ansible/Makefile: deploy-remote (Ansible на узле мониторинга) или deploy (с этой машины)
export ANSIBLE_DEPLOY ?= deploy-remote
# Пароль — тот же, что у нод для registry (ansible local.yml), в репозитории не хранится
export REGISTRY_PASSWORD ?= $(shell sed -n 's/^registry_login_password: *"\{0,1\}\([^"]*\)"\{0,1\} *$$/\1/p' $(ANSIBLE_DIR)/group_vars/all/local.yml 2>/dev/null)

.PHONY: release
release: ## Собрать, загрузить в registry и обновить экспортер (LIMIT=controlplane — часть узлов), только из коммита
	./release.sh
