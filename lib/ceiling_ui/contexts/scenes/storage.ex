defmodule CeilingUI.Contexts.Scenes.Storage do
  require Logger

  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.EtsStorage.Scenes, as: SceneEtsStorage
  alias CeilingUI.FileStorage.Scenes, as: SceneFileStorage
  alias CeilingUI.Models.Scene

  def all do
    SceneEtsStorage.all()
  end

  def get(name) when is_binary(name) do
    SceneEtsStorage.find(name)
  end

  def write(%Scene{} = scene, old_name \\ "") when is_binary(old_name) do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    case SceneFileStorage.write(scene_dir_path, scene, old_name) do
      {:ok, _} ->
        Scenes.broadcast(%{scenes: %{update: scene.name}})
        SceneEtsStorage.delete(old_name)
        {:ok, SceneEtsStorage.update(scene)}

      error ->
        error
    end
  end

  def load_all do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    case SceneFileStorage.load_all(scene_dir_path) do
      {:ok, scenes} ->
        SceneEtsStorage.clear()
        Enum.each(scenes, &SceneEtsStorage.add/1)
        Scenes.broadcast(%{scenes: :loaded})

      {:error, error} ->
        Logger.warning("Failed to load scenes from filesystem: #{inspect(error)}")
    end
  end
end
