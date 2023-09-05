defmodule CeilingUI.Models.Config do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    field(:min_frame_timeout, :integer)
    field(:device_path, :string)

    embeds_one(:layout, CeilingUI.Models.Config.Layout)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:min_frame_timeout, :device_path])
    |> cast_embed(:layout, required: true)
    |> validate_required([:min_frame_timeout, :device_path])
    |> validate_number(:min_frame_timeout, greater_than: 0)
  end
end
