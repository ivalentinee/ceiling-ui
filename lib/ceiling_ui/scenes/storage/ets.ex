defmodule CeilingUI.Scenes.Storage.ETS do
  use GenServer

  alias CeilingUI.Scenes.Scene

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    table = :ets.new(__MODULE__, [:set, :public, :named_table])
    {:ok, table}
  end

  def all do
    __MODULE__
    |> :ets.tab2list()
    |> Enum.map(&from_ets/1)
    |> Enum.sort_by(& &1.name)
  end

  def add(%Scene{} = scene) do
    if :ets.insert_new(__MODULE__, to_ets(scene)) do
      scene
    else
      nil
    end
  end

  def update(%Scene{} = scene) do
    if :ets.insert(__MODULE__, to_ets(scene)) do
      scene
    else
      nil
    end
  end

  def delete(name) do
    :ets.delete(__MODULE__, name)
  end

  def clear do
    :ets.delete_all_objects(__MODULE__)
  end

  def find(name) do
    case :ets.lookup(__MODULE__, name) do
      [scene] -> from_ets(scene)
      [] -> nil
    end
  end

  defp from_ets({_name, scene}), do: scene
  defp to_ets(%Scene{} = scene), do: {scene.name, scene}
end
