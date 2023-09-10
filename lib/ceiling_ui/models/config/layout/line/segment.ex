defmodule CeilingUI.Models.Config.Layout.Line.Segment do
  use Ecto.Schema

  import Ecto.Changeset

  embedded_schema do
    field(:orientation, :string)
    field(:x, :integer)
    field(:y, :integer)
    field(:length, :integer)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:orientation, :x, :y, :length])
    |> validate_required([:orientation, :x, :y, :length])
    |> validate_inclusion(:orientation, ["horizontal", "vertical"])
    |> validate_number(:x, greater_than_or_equal_to: 0)
    |> validate_number(:y, greater_than_or_equal_to: 0)
    |> validate_number(:length, greater_than: 0)
  end
end
