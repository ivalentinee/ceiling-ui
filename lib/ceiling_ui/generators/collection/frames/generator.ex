defmodule CeilingUI.Generators.Collection.Frames.Generator do
  alias CeilingUI.Generators.Collection.Frames

  @behaviour CeilingUI.Generators.Behaviour

  def name, do: "frames"

  def load(params) do
    changeset = Frames.Data.changeset(%Frames.Data{}, params)
    Ecto.Changeset.apply_action(changeset, :insert)
  end

  def render(%Frames.Data{} = data, current_frame) when is_map(data) do
    Frames.Render.render(data, current_frame)
  end
end
