defmodule CeilingUI.Models.Scene.Frame.Line.Segment do
  use Ecto.Schema

  import Ecto.Changeset

  @color_min 0
  @color_max 255
  @color_validation_params [
    greater_than_or_equal_to: @color_min,
    less_than_or_equal_to: @color_max
  ]

  embedded_schema do
    field(:r, :integer)
    field(:g, :integer)
    field(:b, :integer)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:r, :g, :b])
    |> validate_required(:r, @color_validation_params)
    |> validate_required(:g, @color_validation_params)
    |> validate_required(:b, @color_validation_params)
    |> validate_number(:r, @color_validation_params)
    |> validate_number(:g, @color_validation_params)
    |> validate_number(:b, @color_validation_params)
  end
end
