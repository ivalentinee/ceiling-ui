defmodule CeilingUI.Scenes.Storage do
  use GenServer

  require Logger

  alias CeilingUI.Scenes.PubSub
  alias CeilingUI.Scenes.Scene
  alias CeilingUI.Scenes.Storage.ETS, as: ETSStorage
  alias CeilingUI.Scenes.Storage.File, as: FileStorage

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, table} = ETSStorage.init(nil)
    load_all()
    {:ok, table}
  end

  def all do
    ETSStorage.all()
  end

  def get(name) when is_binary(name) do
    case ETSStorage.find(name) do
      %Scene{} = scene -> {:ok, scene}
      _ -> {:error, :not_found}
    end
  end

  def get_file(name) when is_binary(name) do
    case ETSStorage.find(name) do
      %Scene{} = scene -> FileStorage.read(scene)
      _ -> {:error, :not_found}
    end
  end

  def write(file, type) when is_binary(file) and is_binary(type) do
    with {:ok, scene} <- FileStorage.create(file, type) do
      ETSStorage.add(scene)
      {:ok, scene}
    end
  end

  def remove(name) when is_binary(name) do
    with {:ok, scene} <- get(name),
         :ok <- FileStorage.remove(scene) do
      ETSStorage.delete(scene.name)
      {:ok, scene}
    end
  end

  def load_all do
    case FileStorage.load_all() do
      {:ok, scenes} ->
        ETSStorage.clear()
        Enum.each(scenes, &ETSStorage.add/1)
        PubSub.broadcast(%{scenes: :loaded})

      {:error, error} ->
        Logger.warning("Failed to load scenes from filesystem: #{inspect(error)}")
    end
  end
end
