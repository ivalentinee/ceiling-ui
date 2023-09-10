defmodule CeilingUI.Models.CompiledScene.Frame.Line do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    embeds_many(:led_rgb, CeilingUI.Models.CompiledScene.Frame.Line.LEDRGB)
  end
end
