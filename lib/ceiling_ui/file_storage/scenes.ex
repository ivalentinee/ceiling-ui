defmodule CeilingUI.FileStorage.Scenes do
  require Logger

  alias CeilingUI.Models.Scene
  alias Ecto.Changeset

  def load_all(dir_path) do
    case list_files(dir_path) do
      {:ok, paths} -> load_scenes_from_paths(paths)
      error -> error
    end
  end

  defp load_scenes_from_paths(paths) do
    scenes =
      paths
      |> Enum.map(&load_scene_from_path/1)
      |> Enum.filter(fn
        {:ok, _} -> true
        {:error, _} -> false
      end)
      |> Enum.map(fn {:ok, scene} -> scene end)

    {:ok, scenes}
  end

  defp load_scene_from_path(path) do
    with {:ok, file} <- File.read(path),
         {:ok, scene_json} <- Jason.decode(file),
         changeset <- Scene.changeset(%Scene{}, scene_json),
         {:ok, scene = %Scene{}} <- Changeset.apply_action(changeset, :insert) do
      Logger.info("Scene file '#{path}' successfully loaded")
      {:ok, scene}
    else
      {:error, error = %Changeset{}} ->
        Logger.warning("Scene file '#{path}' loading error: '#{display_errors(error)}'")
        {:error, error}

      {:error, error} ->
        Logger.warning("Scene file '#{path}' loading error: #{inspect(error)}")
        {:error, error}
    end
  end

  defp list_files(dir_path) do
    with true <- File.dir?(dir_path),
         {:ok, files} <- File.ls(dir_path) do
      json_filenames =
        files
        |> Enum.filter(fn filename -> String.ends_with?(filename, ".json") end)
        |> Enum.map(&Path.join(dir_path, &1))

      {:ok, json_filenames}
    else
      false -> {:error, "Directory #{dir_path} does not exist"}
      error -> error
    end
  end

  defp display_errors(%Changeset{} = changeset) do
    changeset
    |> Changeset.traverse_errors(fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
    |> Jason.encode!()
  end
end
