defmodule CeilingUI.Runner do
  use Supervisor

  alias __MODULE__.PubSub
  alias __MODULE__.ZoneRunner
  alias CeilingUI.Scenes.Storage, as: SceneStorage

  def start_link(init_arg) do
    Supervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @impl true
  def init(_init_arg) do
    zones = Application.get_env(:ceiling_ui, :config).layout.zones

    zone_runners =
      Enum.map(zones, fn %{name: name} = zone ->
        id = String.to_atom(name)
        %{id: id, start: {ZoneRunner, :start_link, [String.to_atom(name), zone]}}
      end)

    Supervisor.init(zone_runners, strategy: :one_for_one)
  end

  def run_scene(zone_name, scene_name) when is_binary(zone_name) and is_binary(scene_name) do
    case SceneStorage.get(scene_name) do
      {:ok, scene} ->
        ZoneRunner.run_scene(String.to_existing_atom(zone_name), scene)

      _ ->
        {:error, :not_found}
    end
  end

  def stop(zone_name) when is_binary(zone_name) do
    ZoneRunner.stop(String.to_existing_atom(zone_name))
  end

  def subscribe do
    %{layout: %{zones: zones}} = Application.get_env(:ceiling_ui, :config)

    zone_states =
      Enum.map(zones, fn %{name: name} -> ZoneRunner.get_state(String.to_existing_atom(name)) end)

    PubSub.subscribe()
    zone_states
  end
end
