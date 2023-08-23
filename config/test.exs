import Config

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :ceiling_ui, CeilingUIWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "kJvcoz1dFXp6SDgvtg3wmIjy/Zg2DxrxwIOyh8sgPiWH1stmw/89I3Omo8bmEQm3",
  server: false

config :ceiling_ui, :scene_path, "test/support/data/scenes"

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

config :ceiling_ui, :lgbt_50,
  default_frame_timeout: 15,
  vertical_line_count: 3,
  horizontal_line_count: 3,
  vertical_line_led_count: 120,
  horizontal_line_led_count: 120,
  device_path: "/dev/null"

config :ceiling_ui, :lgbt_50_transmitter, CeilingUI.Test.Services.LGBT50.Transmitter
