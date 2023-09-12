defmodule CeilingUI.Models.Scene do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false
  @derive {Jason.Encoder, only: [:name, :frame_timeout_ms, :frames]}

  embedded_schema do
    field(:name, :string)
    field(:frame_timeout_ms, :integer)

    embeds_many(:frames, CeilingUI.Models.Scene.Frame)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:name, :frame_timeout_ms])
    |> cast_embed(:frames, required: true)
    |> validate_required([:name])
    |> validate_number(:frame_timeout_ms, greater_than: 0)
  end
end
