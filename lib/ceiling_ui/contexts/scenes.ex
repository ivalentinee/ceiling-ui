defmodule CeilingUI.Contexts.Scenes do
  require Logger

  alias __MODULE__.CRUD
  alias __MODULE__.Run
  alias __MODULE__.Storage
  alias Phoenix.PubSub

  defdelegate new, to: CRUD
  defdelegate changeset(scene, params), to: CRUD
  defdelegate validate(scene, params), to: CRUD
  defdelegate create(scene, params), to: CRUD
  defdelegate update(scene, params), to: CRUD

  defdelegate current_scene_name, to: Run
  defdelegate run(scene_name), to: Run
  defdelegate stop, to: Run

  defdelegate all, to: Storage
  defdelegate get(name), to: Storage
  defdelegate load_all, to: Storage

  def subscribe do
    PubSub.subscribe(CeilingUI.PubSub, "scenes")
  end

  def broadcast(event) do
    PubSub.broadcast(CeilingUI.PubSub, "scenes", event)
  end
end
