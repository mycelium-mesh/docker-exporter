# Наш форк docker-exporter

Форк [kerams/docker-exporter](https://github.com/kerams/docker-exporter): образ
для нашего registry и выкладка через ansible (роль `docker_exporter`).

## Отличия от upstream

- Статистика контейнеров запрашивается с `one-shot=true`: `/metrics` отвечает
  за миллисекунды вместо ~2 с. Отправлено в upstream:
  [kerams/docker-exporter#5](https://github.com/kerams/docker-exporter/pull/5).
- Метрика `docker_container_memory_anon_bytes` — anon-память контейнера
  (`anon` из memory.stat в cgroup v2, `total_rss` в v1), без файлового кэша:
  `docker_container_memory_used_bytes` включает активный кэш и скачет, когда
  ядро перекладывает страницы между списками active и inactive.
- Метрика `docker_container_memory_shmem_bytes` — shared memory контейнера
  (`shmem` из memory.stat в cgroup v2, `total_shmem` в v1): tmpfs, /dev/shm,
  shared_buffers postgres. В anon не входит, без swap не вытесняется.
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
                         # (LIMIT=controlplane — часть узлов); тег пишется в
                         # ansible group_vars/all/versions.yml — закоммитить там
```
