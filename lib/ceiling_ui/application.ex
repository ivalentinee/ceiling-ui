defmodule CeilingUI.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CeilingUIWeb.Telemetry,
      {Phoenix.PubSub, name: CeilingUI.PubSub},
      CeilingUI.EtsStorage.Scenes,
      CeilingUI.Services.LGBT50.SceneRunner,
      CeilingUI.Services.LGBT50.Transmitter,
      CeilingUIWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: CeilingUI.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    CeilingUIWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
