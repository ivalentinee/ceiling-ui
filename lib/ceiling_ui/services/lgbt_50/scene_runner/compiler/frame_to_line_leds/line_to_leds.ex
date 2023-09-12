defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs.LineToLEDs do
  alias CeilingUI.Models.CompiledScene.Frame.Line, as: CompiledLine
  alias CeilingUI.Models.CompiledScene.Frame.Line.LEDRGB
  alias CeilingUI.Models.Config.Layout.Line, as: LayoutLine
  alias CeilingUI.Models.Config.Layout.Line.Segment, as: LayoutLineSegment
  alias CeilingUI.Models.Scene.Frame.Line
  alias CeilingUI.Models.Scene.Frame.Line.Segment

  def line_to_leds(%LayoutLine{segments: segments}, frame_line) do
    led_rgb =
      segments
      |> Enum.with_index()
      |> Enum.map(&with_frame_line_segment(&1, frame_line))
      |> Enum.flat_map(&segment_color_to_leds/1)

    %CompiledLine{led_rgb: led_rgb}
  end

  defp segment_color_to_leds({%LayoutLineSegment{length: length}, frame_line_segment})
       when is_nil(frame_line_segment) do
    for _ <- 1..length, do: %LEDRGB{r: 0, g: 0, b: 0}
  end

  defp segment_color_to_leds({%LayoutLineSegment{length: length}, %Segment{color: color}}) do
    {r, g, b} = color_to_rgb(color)
    for _ <- 1..length, do: %LEDRGB{r: r, g: g, b: b}
  end

  defp with_frame_line_segment({%LayoutLineSegment{} = layout_line_segment, _index}, frame_line)
       when is_nil(frame_line) do
    {layout_line_segment, nil}
  end

  defp with_frame_line_segment({%LayoutLineSegment{} = layout_line_segment, index}, %Line{
         segments: segments
       }) do
    {layout_line_segment, Enum.at(segments, index)}
  end

  def color_to_rgb(color) when is_binary(color) do
    with <<_::binary-size(1), r::binary-size(2), g::binary-size(2), b::binary-size(2)>> <- color,
         {r, _} <- Integer.parse(r, 16),
         {g, _} <- Integer.parse(g, 16),
         {b, _} <- Integer.parse(b, 16) do
      {r, g, b}
    else
      _ -> {0, 0, 0}
    end
  end
end
