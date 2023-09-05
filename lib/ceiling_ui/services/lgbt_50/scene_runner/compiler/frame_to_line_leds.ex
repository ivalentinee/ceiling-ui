defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs do
  alias CeilingUI.Models.Config.Layout.Line, as: LayoutLine
  alias CeilingUI.Models.Scene.Frame
  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs.LineToLEDs

  def frame_to_line_leds(%Frame{lines: lines}) do
    layout_lines = Config.get().layout.lines

    layout_lines
    |> Enum.with_index()
    |> Enum.map(&with_scene_frame_line(&1, lines))
    |> Enum.map(&line_to_leds/1)
  end

  defp line_to_leds({%LayoutLine{} = line, scene_frame_line}) do
    LineToLEDs.line_to_leds(line, scene_frame_line)
  end

  def with_scene_frame_line({layout_line, index}, scene_frame_lines) do
    {layout_line, Enum.at(scene_frame_lines, index)}
  end
end
