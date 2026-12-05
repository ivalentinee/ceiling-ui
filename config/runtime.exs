import Config

config :ceiling_ui,
       :lgbt_50_config_path,
       System.get_env("LGBT_50_CONF_PATH") ||
         Application.get_env(:ceiling_ui, :lgbt_50_config_path)

{:ok, config} = CeilingUI.Config.load(Application.get_env(:ceiling_ui, :lgbt_50_config_path))
config :ceiling_ui, :config, config

config :ceiling_ui,
       :scene_path,
       System.get_env("SCENE_PATH") ||
         Application.get_env(:ceiling_ui, :scene_path)

if config_env() == :dev do
  # Reload browser tabs when matching files change.
  config :ceiling_ui, CeilingUIWeb.Endpoint,
    live_reload: [
      web_console_logger: true,
      patterns: [
        # Static assets, except user uploads
        ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$"E,
        # Gettext translations
        ~r"priv/gettext/.*\.po$"E,
        # Router, Controllers, LiveViews and LiveComponents
        ~r"lib/ceiling_ui_web/router\.ex$"E,
        ~r"lib/ceiling_ui_web/(controllers|live|components)/.*\.(ex|heex)$"E
      ]
    ]
end

if config_env() == :prod do
  # Since this project is supposed to be run local-only no secret key base is required
  default_secret_key_base = "j+Vn+nVhlspUUMcgnN1qDkSGSeSySOp58tSiDhyu38wNI7sNYmdS+w9ZOpC7X50E"
  secret_key_base = System.get_env("SECRET_KEY_BASE") || default_secret_key_base

  host = System.get_env("PHX_HOST") || "example.com"
  port = String.to_integer(System.get_env("PORT") || "4000")

  config :ceiling_ui, CeilingUIWeb.Endpoint,
    server: true,
    url: [host: host, port: 80, scheme: "http"],
    http: [ip: {0, 0, 0, 0, 0, 0, 0, 0}, port: port],
    secret_key_base: secret_key_base

  config :ceiling_ui, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")
end
