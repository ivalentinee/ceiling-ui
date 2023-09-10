defmodule CeilingUI.Models.CompiledScene.Frame.Line.LEDRGB do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    field(:r, :integer)
    field(:g, :integer)
    field(:b, :integer)
  end
end
