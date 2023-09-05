defmodule CeilingUI.Models.Config.Layout.Line do
  use Ecto.Schema

  import Ecto.Changeset

  embedded_schema do
    field(:orientation, :string)

    embeds_many(:segments, CeilingUI.Models.Config.Layout.Line.Segment)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:orientation])
    |> validate_required([:orientation])
    |> validate_inclusion(:orientation, ["horizontal", "vertical"])
    |> cast_embed(:segments, required: true)
  end
end
