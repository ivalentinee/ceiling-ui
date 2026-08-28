defmodule CeilingUI.Player do
  use Supervisor

  alias CeilingUI.Scenes.Scene
  alias CeilingUI.Scenes.Storage, as: SceneStorage

  def start_link(init_arg) do
    Supervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @impl true
  def init(_init_arg) do
    children = [
      __MODULE__.SceneRunner
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end

  def run(scene_name) when is_binary(scene_name) do
    case SceneStorage.get(scene_name) do
      %Scene{} = scene -> __MODULE__.SceneRunner.run_scene(scene)
      _ -> {:error, :not_found}
    end
  end

  def stop do
    __MODULE__.SceneRunner.stop()
  end
end
