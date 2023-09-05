defmodule CeilingUI.Models.Config.Layout do
  use Ecto.Schema

  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    embeds_many(:lines, CeilingUI.Models.Config.Layout.Line)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [])
    |> cast_embed(:lines, required: true)
  end
end
