defmodule CeilingUI.Scene do
  use Ecto.Schema

  import Ecto.Changeset

  embedded_schema do
    field(:name, :string)

    embeds_many :frames, CeilingUI.Scene.Frame
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:name])
    |> cast_embed(:frames)
    |> validate_required([:name])
  end
end
