defmodule CeilingUI.Models.Scene.Frame do
  use Ecto.Schema

  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:lines]}

  embedded_schema do
    embeds_many(:lines, CeilingUI.Models.Scene.Frame.Line)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:lines)
  end
end
