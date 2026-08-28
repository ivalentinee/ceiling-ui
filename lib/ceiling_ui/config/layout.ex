defmodule CeilingUI.Config.Layout do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    embeds_many :lines, Line do
      field(:led_length, :integer)
    end
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:lines, with: &line_changeset/2, required: true)
  end

  def line_changeset(struct, params) do
    struct
    |> cast(params, [:led_length])
    |> validate_number(:led_length, greater_than: 0)
  end
end
