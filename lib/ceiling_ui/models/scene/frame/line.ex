defmodule CeilingUI.Scene.Frame.Line do
  use Ecto.Schema

  import Ecto.Changeset

  embedded_schema do
    embeds_many :segments, CeilingUI.Scene.Frame.Line.Segment
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:segments)
  end
end
