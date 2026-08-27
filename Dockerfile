FROM elixir:1.20.3 AS dev

EXPOSE 4000

ENV NODE_ENV=development

RUN useradd --uid 1000 -U -ms /bin/bash elixir

RUN apt-get update && \
    apt-get install -y ca-certificates inotify-tools build-essential && \
    apt-get clean

RUN mix local.hex --force && mix local.rebar --force && \
    su -l elixir -c "mix local.hex --force && mix local.rebar --force"

RUN mkdir /app
WORKDIR /app

CMD ["mix", "phx.server"]

## Build release
FROM dev AS build-release

COPY ./ /app

ARG RELEASE_NAME=ceiling_ui
ENV MIX_ENV=prod NODE_ENV=production RELEASE_NAME=${RELEASE_NAME}

RUN mix deps.get && mix assets.deploy && mix release $RELEASE_NAME
RUN tar -C "./_build/prod/rel/${RELEASE_NAME}" -cf release.tar ./

## Release
FROM elixir:1.20.3-slim AS release

RUN mkdir /app
WORKDIR /app

COPY --from=build-release /app/release.tar /app/release.tar

RUN tar -xf release.tar

CMD ["/app/bin/ceiling_ui", "start"]
