FROM elixir:1.15.4-slim AS dev

EXPOSE 4000

ENV NODE_ENV=development

RUN useradd --uid 1000 -U -ms /bin/bash elixir

RUN apt-get update && \
    apt-get install -y inotify-tools build-essential && \
    apt-get clean

RUN mix local.hex --force && mix local.rebar --force && \
    su -l elixir -c "mix local.hex --force && mix local.rebar --force"

RUN mkdir /app
WORKDIR /app
