defmodule CeilingUI.Application do
  use Application

  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.Services.LGBT50.Config

  @impl true
  def start(_type, _args) do
    children = [
      CeilingUIWeb.Telemetry,
      {Phoenix.PubSub, name: CeilingUI.PubSub},
      CeilingUI.EtsStorage.Scenes,
      CeilingUI.Services.LGBT50.SceneRunner,
      CeilingUI.Services.LGBT50.Transmitter,
      CeilingUI.Services.LGBT50.Player,
      CeilingUIWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: CeilingUI.Supervisor]
    supervisor_start_output = Supervisor.start_link(children, opts)

    spawn(fn -> Scenes.load_all() end)
    spawn(fn -> Config.load(Application.get_env(:ceiling_ui, :lgbt_50_config_path)) end)

    supervisor_start_output
  end

  @impl true
  def config_change(changed, _new, removed) do
    CeilingUIWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
