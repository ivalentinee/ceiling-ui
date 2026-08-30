defmodule CeilingUI.Application do
  @moduledoc false

  use Application

  alias CeilingUI.Scenes

  @impl true
  def start(_type, _args) do
    children = [
      CeilingUIWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:ceiling_ui, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: CeilingUI.PubSub},
      Scenes.Storage.ETS,
      Application.get_env(:ceiling_ui, :lgbt_50_transmitter),
      CeilingUI.Runner,
      CeilingUIWeb.Endpoint
    ]

    # TODO: move to some module startup
    # spawn(fn -> Scenes.Storage.load_all() end)

    opts = [strategy: :one_for_one, name: CeilingUI.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    CeilingUIWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
