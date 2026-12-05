defmodule CeilingUI.Config.Layout do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    embeds_many :zones, Zone do
      field(:name, :string)

      embeds_one :dimensions, Dimensions do
        field(:x, :integer)
        field(:y, :integer)
      end

      embeds_many :lines, Line do
        field(:number, :integer)
        field(:led_length, :integer)
        field(:led_per_m, :integer)

        embeds_one :geometry, Geometry do
          embeds_one :start, Start do
            field(:x, :integer)
            field(:y, :integer)
          end

          embeds_one :end, End do
            field(:x, :integer)
            field(:y, :integer)
          end
        end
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
    |> cast_embed(:dimensions, with: &dimensions_changeset/2, required: true)
    |> cast_embed(:lines, with: &line_changeset/2, required: true)
  end

  def dimensions_changeset(struct, params) do
    struct
    |> cast(params, [:x, :y])
    |> validate_required([:x, :y])
    |> validate_number(:x, greater_than: 0)
    |> validate_number(:y, greater_than: 0)
  end

  def line_changeset(struct, params) do
    struct
    |> cast(params, [:number, :led_length, :led_per_m])
    |> validate_required([:number, :led_length, :led_per_m])
    |> validate_number(:number, greater_than_or_equal_to: 0)
    |> validate_number(:led_length, greater_than: 0)
    |> validate_number(:led_per_m, greater_than: 0)
    |> cast_embed(:geometry, with: &geometry_changeset/2, required: true)
  end

  def geometry_changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:start, with: &geometry_point_changeset/2, required: true)
    |> cast_embed(:end, with: &geometry_point_changeset/2, required: true)
  end

  def geometry_point_changeset(struct, params) do
    struct
    |> cast(params, [:x, :y])
    |> validate_required([:x, :y])
    |> validate_number(:x, greater_than_or_equal_to: 0)
    |> validate_number(:y, greater_than_or_equal_to: 0)
  end
end
