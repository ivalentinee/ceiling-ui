import Config

config :ceiling_ui, CeilingUIWeb.Endpoint,
  check_origin: false,
  cache_static_manifest: "priv/static/cache_manifest.json"

# Do not print debug messages in production
config :logger, level: :info
