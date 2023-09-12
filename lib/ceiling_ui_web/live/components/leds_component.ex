defmodule CeilingUIWeb.Components.LEDsComponent do
  use Phoenix.Component

  alias CeilingUI.Contexts.LGBT50
  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUI.Models.CompiledScene.Frame.Line, as: FrameLine
  alias CeilingUI.Models.CompiledScene.Frame.Line.LEDRGB
  alias CeilingUI.Models.Config.Layout.Line
  alias CeilingUI.Models.Config.Layout.Line.Segment

  @grid_size 600
  @line_width 8

  embed_templates "leds_component/*"

  def assigns do
    %{
      grid_size: @grid_size,
      grid_multiplier: grid_multiplier(@grid_size),
      line_width: @line_width,
      offset: @line_width,
      config: LGBT50.config()
    }
  end

  defp x_coordinate(assigns, %Segment{} = segment, led_index) do
    if segment.orientation == "horizontal" do
      segment.y * assigns.grid_multiplier + assigns.offset
    else
      (segment.y + led_index) * assigns.grid_multiplier + assigns.offset
    end
  end

  defp y_coordinate(assigns, %Segment{} = segment, led_index) do
    if segment.orientation == "horizontal" do
      (segment.x + led_index) * assigns.grid_multiplier + assigns.offset
    else
      segment.x * assigns.grid_multiplier + assigns.offset
    end
  end

  defp colors(%CompiledFrame{} = frame) do
    frame.lines
    |> Enum.flat_map(& &1.led_rgb)
    |> Enum.map(&hex_color/1)
    |> Enum.uniq()
    |> Enum.sort()
  end

  defp led_rgb(%Line{} = line, %FrameLine{} = frame_line, segment_index, led_index) do
    index = line_led_index(line, segment_index, led_index)
    Enum.at(frame_line.led_rgb, index) || %LEDRGB{r: 0, g: 0, b: 0}
  end

  defp line_led_index(%Line{} = line, segment_index, led_index) do
    prev_segment_length =
      line.segments
      |> Enum.take(segment_index)
      |> Enum.map(& &1.length)
      |> then(&[0 | &1])
      |> Enum.reduce(&+/2)

    prev_segment_length + led_index
  end

  defp hex_color(%LEDRGB{r: r, g: g, b: b}) do
    "#{value_to_color(r)}#{value_to_color(g)}#{value_to_color(b)}"
  end

  defp value_to_color(value) when is_integer(value) do
    String.pad_leading(Integer.to_string(value, 16), 2, "0")
  end

  defp grid_multiplier(grid_size) do
    if config = LGBT50.config() do
      biggest_dimension = max(config.width, config.height)
      grid_size / biggest_dimension
    else
      nil
    end
  end
end
