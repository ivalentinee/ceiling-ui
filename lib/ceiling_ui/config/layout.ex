defmodule CeilingUI.Config.Layout do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    embeds_many :zones, Zone do
      field(:name, :string)

      embeds_many :lines, Line do
        field(:number, :integer)

        field(:led_length, :integer)
      end
    end
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:zones, with: &zone_changeset/2, required: true)
  end

  def zone_changeset(struct, params) do
    struct
    |> cast(params, [:name])
    |> validate_required([:name])
    |> cast_embed(:lines, with: &line_changeset/2, required: true)
  end

  def line_changeset(struct, params) do
    struct
    |> cast(params, [:number, :led_length])
    |> validate_required([:number, :led_length])
    |> validate_number(:number, greater_than_or_equal_to: 0)
    |> validate_number(:led_length, greater_than: 0)
  end
end
