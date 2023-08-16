defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler.LineLEDsToMessages do
  @begin_message ~c"["
  @end_message ~c"]"

  def line_leds_to_messages(line_leds, line_index) when is_list(line_leds) do
    line_leds
    |> Enum.chunk_every(max_led_per_message())
    |> Enum.with_index()
    |> Enum.flat_map(fn {leds, chunk_index} ->
      leds_to_messages(line_index, chunk_index, leds)
    end)
  end

  defp leds_to_messages(line_index, chunk_index, leds)
       when is_integer(line_index) and is_integer(chunk_index) and is_list(leds) do
    {reversed_r_list, reversed_g_list, reversed_b_list} =
      Enum.reduce(leds, {[], [], []}, fn {r, g, b}, {r_list, g_list, b_list} ->
        {[r | r_list], [g | g_list], [b | b_list]}
      end)

    char_r_list = Enum.reverse(reversed_r_list)
    char_g_list = Enum.reverse(reversed_g_list)
    char_b_list = Enum.reverse(reversed_b_list)

    [
      value_list_to_chunk_color_message(?r, line_index, chunk_index, char_r_list),
      value_list_to_chunk_color_message(?g, line_index, chunk_index, char_g_list),
      value_list_to_chunk_color_message(?b, line_index, chunk_index, char_b_list)
    ]
  end

  defp value_list_to_chunk_color_message(color, line_index, chunk_index, value_list)
       when is_integer(color) and is_integer(line_index) and is_integer(chunk_index) and
              is_list(value_list) do
    chunk_preambule = [color, line_index, chunk_index]
    @begin_message ++ chunk_preambule ++ value_list ++ @end_message
  end

  defp max_led_per_message, do: Application.get_env(:ceiling_ui, :lgbt_50)[:max_led_per_message]
end
