defmodule CeilingUI.Contexts.Scenes.Run do
  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.Contexts.Scenes.Storage
  alias CeilingUI.Services.LGBT50.SceneRunner

  def current_scene_name do
    SceneRunner.current_scene_name()
  end

  def run(scene_name) when is_binary(scene_name) do
    scene = Storage.get(scene_name)

    if scene do
      SceneRunner.run_scene(scene)
      Scenes.broadcast(%{scenes: %{run: scene.name}})
      :ok
    else
      {:error, :not_found}
    end
  end

  def stop do
    SceneRunner.stop()
    Scenes.broadcast(%{scenes: :stop})
  end
end
