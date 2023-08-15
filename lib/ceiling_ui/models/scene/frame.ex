defmodule CeilingUI.Models.Scene.Frame do
  use Ecto.Schema

  import Ecto.Changeset

  embedded_schema do
    embeds_many(:vertical_lines, CeilingUI.Models.Scene.Frame.Line)
    embeds_many(:horizontal_lines, CeilingUI.Models.Scene.Frame.Line)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:vertical_lines)
    |> cast_embed(:horizontal_lines)
  end
end
