defmodule CeilingUI.Scenes.Storage.File do
  require Logger

  alias CeilingUI.Scenes.Scene
  alias Ecto.Changeset

  import CeilingUI.Utils.DisplayChangesetErrors

  def load_all do
    case list_files() do
      {:ok, paths} -> load_scenes_from_paths(paths)
      error -> error
    end
  end

  def read(%Scene{filename: filename}) when is_binary(filename) do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    File.read(Path.join(scene_dir_path, filename))
  end

  def create(scene_src, type) when is_binary(scene_src) and is_binary(type) do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)
    path = Path.join(scene_dir_path, "#{random_string()}.#{type}")

    with {:ok, scene} <- load_scene(scene_src, path),
         :ok <- File.write(path, scene_src) do
      {:ok, scene}
    end
  end

  def remove(%Scene{filename: filename}) when is_binary(filename) do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)
    File.rm(Path.join(scene_dir_path, filename))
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
    with {:ok, scene_src} <- File.read(path),
         {:ok, scene} <- load_scene(scene_src, path) do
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

  defp load_scene(scene_src, path) do
    with {:ok, scene_params} <- decode(scene_src, path),
         scene_params = Map.put(scene_params, "filename", Path.basename(path)),
         changeset <- Scene.changeset(%Scene{}, scene_params),
         {:ok, scene = %Scene{}} <- Changeset.apply_action(changeset, :insert) do
      {:ok, scene}
    else
      error -> error
    end
  end

  defp list_files do
    scene_dir_path = Application.get_env(:ceiling_ui, :scene_path)

    with true <- File.dir?(scene_dir_path),
         {:ok, files} <- File.ls(scene_dir_path) do
      scene_filenames =
        files
        |> Enum.filter(fn filename ->
          String.ends_with?(filename, ".json") || String.ends_with?(filename, ".toml")
        end)
        |> Enum.map(&Path.join(scene_dir_path, &1))

      {:ok, scene_filenames}
    else
      false -> {:error, "Directory #{scene_dir_path} does not exist"}
      error -> error
    end
  end

  defp decode(file, filename) do
    case Path.extname(filename) do
      ".toml" -> TomlElixir.decode(file)
      ".json" -> Jason.decode(file)
    end
  end

  defp random_string do
    to_string(trunc(:rand.uniform() * 10_000_000))
  end
end
