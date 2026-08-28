defmodule CeilingUI.Scenes.Storage do
  require Logger

  alias CeilingUI.Scenes.ETSStorage
  alias CeilingUI.Scenes.FileStorage
  alias CeilingUI.Scenes.PubSub
  alias CeilingUI.Scenes.Scene

  def all do
    ETSStorage.all()
  end

  def get(name) when is_binary(name) do
    ETSStorage.find(name)
  end

  def write(%Scene{} = scene, old_name \\ "") when is_binary(old_name) do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    case FileStorage.write(scene_dir_path, scene, old_name) do
      {:ok, _} ->
        PubSub.broadcast(%{scenes: %{update: scene.name}})
        ETSStorage.delete(old_name)
        {:ok, ETSStorage.update(scene)}

      error ->
        error
    end
  end

  def load_all do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    case FileStorage.load_all(scene_dir_path) do
      {:ok, scenes} ->
        ETSStorage.clear()
        Enum.each(scenes, &ETSStorage.add/1)
        PubSub.broadcast(%{scenes: :loaded})

      {:error, error} ->
        Logger.warning("Failed to load scenes from filesystem: #{inspect(error)}")
    end
  end
end
