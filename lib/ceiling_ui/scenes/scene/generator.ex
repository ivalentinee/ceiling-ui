defmodule CeilingUI.Scenes.Scene.Generator do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false
  @derive {Jason.Encoder, only: [:type]}

  embedded_schema do
    field(:type, :string)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:type])
    |> validate_required([:type])
    |> validate_inclusion(:type, ["generator"])
  end
end
