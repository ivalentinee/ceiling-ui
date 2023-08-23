defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.LineLEDsToMessages do
  @begin_message ~c"["
  @end_message ~c"]"

  def leds_to_messages(line_leds, line_index, offset \\ 0)
      when is_list(line_leds) and is_integer(line_index) do
    {r_list, g_list, b_list} = split_line_leds_to_rgb(line_leds)

    [
      color_value_list_to_color_message(?r, line_index, offset, r_list),
      color_value_list_to_color_message(?g, line_index, offset, g_list),
      color_value_list_to_color_message(?b, line_index, offset, b_list)
    ]
  end

  defp color_value_list_to_color_message(color, line_index, offset, value_list)
       when is_integer(color) and is_integer(line_index) and is_integer(offset) and
              is_list(value_list) do
    chunk_preambule = [color, line_index, offset]
    @begin_message ++ chunk_preambule ++ value_list ++ @end_message
  end

  defp split_line_leds_to_rgb(line_leds) when is_list(line_leds) do
    {reversed_r_list, reversed_g_list, reversed_b_list} =
      Enum.reduce(line_leds, {[], [], []}, fn {r, g, b}, {r_list, g_list, b_list} ->
        {[r | r_list], [g | g_list], [b | b_list]}
      end)

    r_list = Enum.reverse(reversed_r_list)
    g_list = Enum.reverse(reversed_g_list)
    b_list = Enum.reverse(reversed_b_list)

    {r_list, g_list, b_list}
  end
end
