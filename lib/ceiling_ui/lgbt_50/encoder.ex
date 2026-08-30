defmodule CeilingUI.LGBT50.Encoder do
  @moduledoc """
  Light Group Binary Transport - Encoder

  For whatever reason, encodes all the data as actual chars, not binaries
  Sends color per message: `[r,<line number>,<offset = 0>,<comma-separated-values>]`, e.g. `[r,1,0,126,15,0][g,1,0,27,0,35][b,1,0,14,88,282]`
  """

  alias CeilingUI.Runner.ZoneRunner.Render.Frame.Line
  alias CeilingUI.Runner.ZoneRunner.Render.Frame.Line.LEDRGB

  @begin_message ~c"["
  @end_message ~c"]"
  @value_separator ?,

  def concat_messages(lgbt_50_messages) when is_list(lgbt_50_messages) do
    lgbt_50_messages
    |> Enum.reverse()
    |> Enum.reduce(&++/2)
  end

  def leds_to_messages(%Line{led_rgb: led_rgb, number: line_number})
      when is_integer(line_number) do
    {r_list, g_list, b_list} = split_line_leds_to_rgb(led_rgb)

    [
      color_value_list_to_color_message(?r, line_number, r_list),
      color_value_list_to_color_message(?g, line_number, g_list),
      color_value_list_to_color_message(?b, line_number, b_list)
    ]
  end

  defp split_line_leds_to_rgb(led_rgb) when is_list(led_rgb) do
    {reversed_r_list, reversed_g_list, reversed_b_list} =
      Enum.reduce(led_rgb, {[], [], []}, fn %LEDRGB{r: r, g: g, b: b}, {r_list, g_list, b_list} ->
        {[r | r_list], [g | g_list], [b | b_list]}
      end)

    r_list = Enum.reverse(reversed_r_list)
    g_list = Enum.reverse(reversed_g_list)
    b_list = Enum.reverse(reversed_b_list)

    {r_list, g_list, b_list}
  end

  defp color_value_list_to_color_message(color, line_index, value_list)
       when is_integer(color) and is_integer(line_index) and is_list(value_list) do
    offset = 0
    chunk_preambule = [color, encode_value(line_index), encode_value(offset)]
    encoded_values = Enum.map(value_list, &encode_value/1)
    message = Enum.intersperse(chunk_preambule ++ encoded_values, @value_separator)
    @begin_message ++ List.flatten(message) ++ @end_message
  end

  defp encode_value(value) when is_integer(value) do
    value |> to_string() |> to_charlist()
  end
end
