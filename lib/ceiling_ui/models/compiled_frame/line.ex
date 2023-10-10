defmodule CeilingUI.Models.CompiledFrame.Line do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    embeds_many(:led_rgb, CeilingUI.Models.CompiledFrame.Line.LEDRGB)
  end
end
