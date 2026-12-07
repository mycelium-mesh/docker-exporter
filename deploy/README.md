# Наш форк docker-exporter

Форк [kerams/docker-exporter](https://github.com/kerams/docker-exporter): образ
для нашего registry и выкладка через ansible (роль `docker_exporter`).

## Отличия от upstream

- Статистика контейнеров запрашивается с `one-shot=true`: `/metrics` отвечает
  за миллисекунды вместо ~2 с. Отправлено в upstream:
  [kerams/docker-exporter#5](https://github.com/kerams/docker-exporter/pull/5).
- Каталог `deploy/` — только наш. Upstream-файлы вне PR не меняем, чтобы merge
  из upstream проходил без конфликтов.

## Remotes

- `origin` — mycelium-mesh/docker-exporter (push сюда, `pushRemote=origin`)
- `upstream` — kerams/docker-exporter (только fetch)

## Обновление из upstream

```sh
git fetch upstream
git switch master
git merge upstream/master   # не rebase: история форка уже опубликована
git push
make -C deploy release
```


## Команды

```sh
make -C deploy image     # образ docker-exporter:local
make -C deploy run       # запустить его на 127.0.0.1:9417
make -C deploy release   # собрать, загрузить в registry и обновить узлы
                         # (LIMIT=controlplane — часть узлов), только из коммита
```
