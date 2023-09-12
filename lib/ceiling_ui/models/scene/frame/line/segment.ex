defmodule CeilingUI.Models.Scene.Frame.Line.Segment do
  use Ecto.Schema

  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:color]}

  embedded_schema do
    field(:color, :string)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:color])
    |> validate_required(:color)
    |> validate_format(:color, ~r/#[0-9a-fA-F]{6}/)
  end
end
