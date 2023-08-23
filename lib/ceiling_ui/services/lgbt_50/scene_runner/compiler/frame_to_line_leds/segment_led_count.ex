defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs.SegmentLEDCount do
  def led_count_per_segment(segment_count, line_led_count) do
    floored_segment_led_count = floor(line_led_count / segment_count)
    remaining_leds = line_led_count - floored_segment_led_count * segment_count

    floored_led_count_per_segment =
      for index <- 1..segment_count do
        if index < remaining_leds do
          floored_segment_led_count + 1
        else
          floored_segment_led_count
        end
      end

    floored_led_count_per_segment
  end
end
