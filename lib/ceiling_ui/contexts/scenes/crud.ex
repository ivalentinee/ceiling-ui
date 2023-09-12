defmodule CeilingUI.Contexts.Scenes.CRUD do
  alias CeilingUI.Contexts.Scenes.Storage
  alias CeilingUI.Models.Scene
  alias CeilingUI.Models.Scene.Frame
  alias Ecto.Changeset

  def new do
    %Scene{frames: [%Frame{lines: []}]}
  end

  def changeset(%Scene{} = scene, params) do
    Scene.changeset(scene, params)
  end

  def validate(%Scene{} = scene, params) do
    scene
    |> changeset(params)
    |> Map.put(:action, :insert)
  end

  def create(_scene, params \\ %{}) do
    changeset = Scene.changeset(%Scene{}, params)

    case Changeset.apply_action(changeset, :insert) do
      {:ok, %Scene{} = new_scene} -> Storage.write(new_scene, new_scene.name)
      error -> error
    end
  end

  def update(%Scene{} = scene, params \\ %{}) do
    changeset = Scene.changeset(scene, params)

    case Changeset.apply_action(changeset, :update) do
      {:ok, %Scene{} = updated_scene} -> Storage.write(updated_scene, scene.name)
      error -> error
    end
  end
end
