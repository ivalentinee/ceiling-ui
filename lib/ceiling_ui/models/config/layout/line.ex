defmodule CeilingUI.Models.Config.Layout.Line do
  use Ecto.Schema

  import Ecto.Changeset

  embedded_schema do
    embeds_many(:segments, CeilingUI.Models.Config.Layout.Line.Segment)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:segments, required: true)
  end
end
