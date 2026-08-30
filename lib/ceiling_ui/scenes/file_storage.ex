defmodule CeilingUI.Scenes.FileStorage do
  require Logger

  alias CeilingUI.Scenes.Scene
  alias Ecto.Changeset

  import CeilingUI.Utils.DisplayChangesetErrors

  def load_all(dir_path) do
    case list_files(dir_path) do
      {:ok, paths} -> load_scenes_from_paths(paths)
      error -> error
    end
  end

  def write(dir_path, %Scene{} = scene, old_name \\ "") when is_binary(dir_path) do
    scene_filename = filename(scene.name)
    old_scene_filename = filename(old_name)

    with {:ok, json} <- Jason.encode(scene, pretty: true),
         :ok <- File.write(Path.join(dir_path, scene_filename), json) do
      if scene_filename != old_scene_filename,
        do: File.rm(Path.join(dir_path, old_scene_filename))

      {:ok, json}
    else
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
         {:ok, scene_json} <- decode(file, path),
         changeset <- Scene.changeset(%Scene{}, scene_json),
         {:ok, scene = %Scene{}} <- Changeset.apply_action(changeset, :insert) do
      Logger.info("Scene file '#{path}' successfully loaded")
      {:ok, scene}
    else
      {:error, changeset = %Changeset{}} ->
        Logger.warning("Scene file '#{path}' loading error: '#{display_errors(changeset)}'")
        {:error, changeset}

      {:error, error} ->
        Logger.warning("Scene file '#{path}' loading error: #{inspect(error)}")
        {:error, error}
    end
  end

  defp list_files(dir_path) do
    with true <- File.dir?(dir_path),
         {:ok, files} <- File.ls(dir_path) do
      scene_filenames =
        files
        |> Enum.filter(fn filename ->
          String.ends_with?(filename, ".json") || String.ends_with?(filename, ".toml")
        end)
        |> Enum.map(&Path.join(dir_path, &1))

      {:ok, scene_filenames}
    else
      false -> {:error, "Directory #{dir_path} does not exist"}
      error -> error
    end
  end

  defp filename(name) when is_binary(name) do
    normalized_name = Regex.replace(~r/[^\p{L}0-9-+]/, name, "_")
    "#{normalized_name}.json"
  end

  defp decode(file, filename) do
    case Path.extname(filename) do
      ".toml" -> TomlElixir.decode(file)
      ".json" -> Jason.decode(file)
    end
  end
end
