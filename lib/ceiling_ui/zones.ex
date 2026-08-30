defmodule CeilingUI.Zones do
  use Supervisor

  alias CeilingUI.Scenes.Scene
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
        %{id: id, start: {__MODULE__.ZoneRunner, :start_link, [String.to_atom(name), zone]}}
      end)

    Supervisor.init(zone_runners, strategy: :one_for_one)
  end

  def run_scene(zone_name, scene_name) when is_binary(zone_name) and is_binary(scene_name) do
    case SceneStorage.get(scene_name) do
      %Scene{} = scene ->
        __MODULE__.ZoneRunner.run_scene(String.to_existing_atom(zone_name), scene)

      _ ->
        {:error, :not_found}
    end
  end

  def stop(zone_name) when is_binary(zone_name) do
    __MODULE__.ZoneRunner.stop(String.to_existing_atom(zone_name))
  end
end
