defmodule CeilingUI.Application do
  use Application

  alias CeilingUI.Contexts.Scenes

  @impl true
  def start(_type, _args) do
    children = [
      CeilingUIWeb.Telemetry,
      {Phoenix.PubSub, name: CeilingUI.PubSub},
      CeilingUI.EtsStorage.Scenes,
      CeilingUI.Services.LGBT50,
      CeilingUIWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: CeilingUI.Supervisor]
    supervisor_start_output = Supervisor.start_link(children, opts)

    spawn(fn -> Scenes.load_all() end)

    supervisor_start_output
  end

  @impl true
  def config_change(changed, _new, removed) do
    CeilingUIWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
