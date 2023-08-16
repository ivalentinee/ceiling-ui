defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs do
  alias CeilingUI.Models.Scene.Frame
  alias CeilingUI.Models.Scene.Frame.Line
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs.LineToLEDs

  def frame_to_line_leds(%Frame{
        vertical_lines: vertical_lines,
        horizontal_lines: horizontal_lines
      }) do
    vertical_line_leds = Enum.map(vertical_lines, &vertical_line_to_leds/1)
    horizontal_line_leds = Enum.map(horizontal_lines, &horizontal_line_to_leds/1)

    vertical_line_leds ++ horizontal_line_leds
  end

  defp vertical_line_to_leds(%Line{} = line) do
    LineToLEDs.line_to_leds(
      line,
      horizontal_line_count(),
      vertical_line_led_count()
    )
  end

  defp horizontal_line_to_leds(%Line{} = line) do
    LineToLEDs.line_to_leds(
      line,
      vertical_line_count(),
      horizontal_line_led_count()
    )
  end

  defp vertical_line_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:vertical_line_count]

  defp horizontal_line_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:vertical_line_count]

  defp vertical_line_led_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:vertical_line_led_count]

  defp horizontal_line_led_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:horizontal_line_led_count]
end
