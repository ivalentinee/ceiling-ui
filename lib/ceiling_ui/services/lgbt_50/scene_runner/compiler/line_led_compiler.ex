defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.LineLEDsToMessages do
  alias CeilingUI.Models.CompiledScene.Frame.Line
  alias CeilingUI.Models.CompiledScene.Frame.Line.LEDRGB
  alias CeilingUI.Services.LGBT50.Config

  @begin_message ~c"["
  @end_message ~c"]"
  @value_separator ?,

  def leds_to_messages(%Line{led_rgb: led_rgb}, line_index, offset \\ 0)
      when is_integer(line_index) do
    {r_list, g_list, b_list} = split_line_leds_to_rgb(led_rgb)

    [
      color_value_list_to_color_message(?r, line_index, offset, r_list),
      color_value_list_to_color_message(?g, line_index, offset, g_list),
      color_value_list_to_color_message(?b, line_index, offset, b_list)
    ]
  end

  defp color_value_list_to_color_message(color, line_index, offset, value_list)
       when is_integer(color) and is_integer(line_index) and is_integer(offset) and
              is_list(value_list) do
    chunk_preambule = [color, encode_value(line_index), encode_value(offset)]
    encoded_values = Enum.map(value_list, &encode_value/1)
    message = Enum.intersperse(chunk_preambule ++ encoded_values, @value_separator)
    @begin_message ++ List.flatten(message) ++ @end_message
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

  defp encode_value(value) when is_integer(value) do
    if Config.get().encoding == "characters" do
      value |> to_string() |> to_charlist()
    else
      [value]
    end
  end
end
