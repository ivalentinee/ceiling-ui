import Config

config :ceiling_ui, :scene_path, "test/support/data/scenes"
config :ceiling_ui, :lgbt_50_config_path, "test/support/data/lgbt_50_config.json"
config :ceiling_ui, :lgbt_50_transmitter, CeilingUI.Test.Services.LGBT50.Transmitter

config :ceiling_ui, CeilingUIWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "6z/K3LrPN3Cf+IJrUckzYctQMLg5PeJ5sUecildDTwBgsPTps12xqgpKAJXL7X2F",
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  enable_expensive_runtime_checks: true

config :phoenix,
  sort_verified_routes_query_params: true
