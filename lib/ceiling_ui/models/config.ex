defmodule CeilingUI.Models.Config do
  use Ecto.Schema

  import Ecto.Changeset

  alias CeilingUI.Models.Config.GetDimensions

  @primary_key false

  embedded_schema do
    field(:min_frame_timeout, :integer)
    field(:device_path, :string)
    field(:width, :integer)
    field(:height, :integer)
    field(:encoding, :string, default: "binary")

    embeds_one(:layout, CeilingUI.Models.Config.Layout)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:min_frame_timeout, :device_path, :encoding])
    |> cast_embed(:layout, required: true)
    |> validate_required([:min_frame_timeout, :device_path])
    |> validate_number(:min_frame_timeout, greater_than: 0)
    |> put_width_and_height()
    |> validate_required([:width, :height])
    |> validate_inclusion(:encoding, ["binary", "characters"])
  end

  defp put_width_and_height(%Ecto.Changeset{} = changeset) do
    case GetDimensions.get_dimensions(changeset) do
      {width, height} -> changeset |> put_change(:width, width) |> put_change(:height, height)
      _ -> changeset
    end
  end
end
