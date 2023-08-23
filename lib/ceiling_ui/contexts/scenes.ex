defmodule CeilingUI.Contexts.Scenes do
  require Logger

  alias CeilingUI.EtsStorage.Scenes, as: SceneEtsStorage
  alias CeilingUI.FileStorage.Scenes, as: SceneFileStorage
  alias CeilingUI.Services.LGBT50.SceneRunner

  def all do
    SceneEtsStorage.all()
  end

  def run(scene_name) when is_binary(scene_name) do
    scene = SceneEtsStorage.find(scene_name)

    if scene do
      SceneRunner.run_scene(scene)
      :ok
    else
      {:error, :not_found}
    end
  end

  def stop do
    SceneRunner.stop()
  end

  def load_all do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    case SceneFileStorage.load_all(scene_dir_path) do
      {:ok, scenes} ->
        SceneEtsStorage.clear()
        Enum.each(scenes, &SceneEtsStorage.add/1)

      {:error, error} ->
        Logger.warning("Failed to load scenes from filesystem: #{inspect(error)}")
    end
  end
end
