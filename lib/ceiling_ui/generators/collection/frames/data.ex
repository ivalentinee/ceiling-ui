defmodule CeilingUI.Generators.Collection.Frames.Data do
  use Ecto.Schema

  import Ecto.Changeset

  alias CeilingUI.Scenes.Scene.Color

  @primary_key false
  @derive {Jason.Encoder, only: [:name]}
  @line_modes ["gradient", "blocks", "led"]
  @line_offset_units ["led", "percent"]

  embedded_schema do
    field(:name, :string)

    embeds_many :frames, Frame do
      embeds_many :lines, Line do
        field(:offset, :integer)
        field(:offset_unit, :string)
        field(:mode, :string, default: "gradient")

        embeds_many :colors, Color do
          field(:r, :integer)
          field(:g, :integer)
          field(:b, :integer)
        end
      end
    end
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:name])
    |> validate_required([:name])
    |> validate_inclusion(:name, ["frames"])
    |> cast_embed(:frames, with: &frame_changeset/2, required: true)
  end

  def frame_changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:lines, with: &line_changeset/2, required: true)
  end

  def line_changeset(struct, params) do
    struct
    |> cast(normalize_color_params(params), [:mode])
    |> cast_line_offset(params)
    |> validate_inclusion(:mode, @line_modes)
    |> validate_number(:offset, greater_than: 0)
    |> validate_inclusion(:offset_unit, @line_offset_units)
    |> cast_embed(:colors, with: &color_changeset/2, required: true)
  end

  def cast_line_offset(changeset, params) do
    raw_value = Map.get(params, "offset")

    with true <- is_binary(raw_value),
         [_, value_string, percent_mark] <- Regex.run(~r/(-?[0-9]+)(\%?)/, raw_value),
         {value, _} <- Integer.parse(value_string) do
      offset_unit = if percent_mark == "%", do: "percent", else: "led"
      normalized_value = if offset_unit == "percent", do: rem(value, 100), else: value

      changeset
      |> put_change(:offset, normalized_value)
      |> put_change(:offset_unit, offset_unit)
    else
      _ -> changeset
    end
  end

  defp color_changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_colors(params)
  end

  defp cast_colors(changeset, params) do
    raw_value = Map.get(params, "color")

    case Color.parse(raw_value) do
      {:ok, r, g, b} ->
        changeset
        |> put_change(:r, r)
        |> put_change(:g, g)
        |> put_change(:b, b)
        |> validate_required([:r, :g, :b])

      _ ->
        add_error(changeset, :color, "invalid")
    end
  end

  defp normalize_color_params(params) when is_map(params) do
    color_params = Map.get(params, "colors")
    normalized_color_params = Enum.map(color_params, fn color -> %{"color" => color} end)
    Map.put(params, "colors", normalized_color_params)
  end
end
