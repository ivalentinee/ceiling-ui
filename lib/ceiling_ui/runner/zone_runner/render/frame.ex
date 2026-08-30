defmodule CeilingUI.Runner.ZoneRunner.Render.Frame do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    field(:lgbt_50_message, :binary)

    field(:render_context, :map)

    embeds_many :lines, Line do
      field(:number, :integer)

      embeds_many :led_rgb, LEDRGB do
        field(:r, :integer)
        field(:g, :integer)
        field(:b, :integer)
      end
    end
  end
end
