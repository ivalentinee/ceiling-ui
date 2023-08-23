import Config

# lgbt_50_file_path =
#   if System.get_env("LGBT_50_CONF_PATH") do
#     System.get_env("LGBT_50_CONF_PATH")
#   else
#     "lgbt_50.exs"
#   end

# if File.exists?("config/#{lgbt_50_file_path}") do
#   import_config lgbt_50_file_path
# end

if config_env() == :prod do
  # Since this project is supposed to be run local-only no secret key base is required
  default_secret_key_base = "j+Vn+nVhlspUUMcgnN1qDkSGSeSySOp58tSiDhyu38wNI7sNYmdS+w9ZOpC7X50E"
  secret_key_base = System.get_env("SECRET_KEY_BASE") || default_secret_key_base

  host = System.get_env("PHX_HOST") || "example.com"
  port = String.to_integer(System.get_env("PORT") || "4000")

  config :ceiling_ui, CeilingUIWeb.Endpoint,
    server: true,
    url: [host: host, port: 80, scheme: "http"],
    http: [
      ip: {0, 0, 0, 0, 0, 0, 0, 0},
      port: port
    ],
    secret_key_base: secret_key_base
end
