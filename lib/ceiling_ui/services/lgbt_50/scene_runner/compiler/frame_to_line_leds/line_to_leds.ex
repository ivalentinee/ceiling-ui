defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs.LineToLEDs do
  alias CeilingUI.Models.Scene.Frame.Line
  alias CeilingUI.Models.Scene.Frame.Line.Segment
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs.SegmentLEDCount

  def line_to_leds(%Line{segments: segments}, intersecting_line_count, line_led_count) do
    segment_count = intersecting_line_count - 1

    segments
    |> pad_segments_to_count(segment_count)
    |> Enum.zip(SegmentLEDCount.led_count_per_segment(segment_count, line_led_count))
    |> Enum.map(&segment_color_to_leds/1)
    |> List.flatten()
  end

  defp segment_color_to_leds({%Segment{r: r, g: g, b: b}, segment_led_count}) do
    for _ <- 1..segment_led_count, do: {r, g, b}
  end

  defp pad_segments_to_count(segments, segment_count)
       when is_list(segments) and is_integer(segment_count) do
    if Enum.count(segments) >= segment_count do
      Enum.take(segments, segment_count)
    else
      unlit_segments =
        for _ <- 0..(segment_count - Enum.count(segments)), do: %Segment{r: 0, g: 0, b: 0}

      segments ++ unlit_segments
    end
  end
end
