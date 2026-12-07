# Сборка из исходников для нашего registry (make -C deploy release); контекст —
# корень репозитория. Dockerfile в корне — upstream: он копирует бинарник,
# собранный build.sh на хосте
FROM rust:1-alpine AS build
RUN apk add --no-cache musl-dev
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/src/target \
    cargo build --release --locked && cp target/release/docker-exporter /docker-exporter

FROM scratch
ARG GIT_COMMIT=""
LABEL GIT_COMMIT=$GIT_COMMIT
COPY --from=build /docker-exporter /
EXPOSE 9417
ENTRYPOINT ["/docker-exporter"]
