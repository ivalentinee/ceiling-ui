defmodule CeilingUI.Models.Scene.Frame.Line do
  use Ecto.Schema

  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:segments]}

  embedded_schema do
    embeds_many(:segments, CeilingUI.Models.Scene.Frame.Line.Segment)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:segments)
  end
end
