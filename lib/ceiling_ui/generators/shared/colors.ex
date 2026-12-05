defmodule CeilingUI.Generators.Shared.Colors do
  alias CeilingUI.Generators.Shared.Offset
  alias CeilingUI.Runner.ZoneRunner.Render.Frame

  def leds_by_colors(
        {%{led_length: led_length, number: number} = _layout_line, nil = _frame_line}
      ) do
    led_rgb = for _ <- 1..led_length, do: %Frame.Line.LEDRGB{r: 0, g: 0, b: 0}
    %Frame.Line{led_rgb: led_rgb, number: number}
  end

  def leds_by_colors(
        {%{led_length: led_length, number: number} = _layout_line,
         %{colors: _colors, mode: "gradient"} = _frame_line}
      ) do
    # NOTE: "gradient" is not implemented
    led_rgb = for _ <- 1..led_length, do: %Frame.Line.LEDRGB{r: 0, g: 0, b: 0}
    %Frame.Line{led_rgb: led_rgb, number: number}
  end

  def leds_by_colors(
        {%{led_length: led_length, number: number} = _layout_line,
         %{colors: colors, mode: "blocks"} = frame_line}
      ) do
    block_size = round(led_length / Enum.count(colors))

    led_rgb =
      for led_number <- 0..(led_length - 1) do
        block_number = div(led_number, block_size)
        block_number = ceil(block_number, Enum.count(colors) - 1)
        color = Enum.at(colors, block_number)
        %Frame.Line.LEDRGB{r: color.r, g: color.g, b: color.b}
      end

    %Frame.Line{led_rgb: Offset.offset(frame_line, led_rgb), number: number}
  end

  def leds_by_colors(
        {%{led_length: led_length, number: number} = _layout_line,
         %{colors: _colors, mode: "led"} = _frame_line}
      ) do
    # NOTE: "led" is not implemented
    led_rgb = for _ <- 1..led_length, do: %Frame.Line.LEDRGB{r: 0, g: 0, b: 0}
    %Frame.Line{led_rgb: led_rgb, number: number}
  end

  defp ceil(number, target) do
    if number > target, do: target, else: number
  end
end
