defmodule CeilingUI.Test.LGBT50.Parse do
  @color_count 3

  def parse_messages(full_message) when is_list(full_message) do
    full_message
    |> Enum.reverse()
    |> Enum.reduce([[]], fn char, [message | messages] ->
      case char do
        ?[ -> [[] | [message | messages]]
        ?] -> [message | messages]
        _ -> [[char | message] | messages]
      end
    end)
    |> Enum.reject(&(&1 == []))
  end

  def expected_message_count(zone_name) when is_binary(zone_name) do
    zone =
      Enum.find(Application.get_env(:ceiling_ui, :config).layout.zones, &(&1.name == zone_name))

    Enum.count(zone.lines) * @color_count
  end

  def get_values_by_line_and_color(messages, line_number, color) do
    Enum.find_value(messages, fn message ->
      [message_color, _, message_line_number, _, _offset, _ | values] = message

      line_number == message_line_number && color == message_color &&
        line_charlist_to_values(values)
    end)
  end

  defp line_charlist_to_values(line_values_charlist) do
    line_values_charlist
    |> to_string()
    |> String.split(",")
    |> Enum.map(&String.to_integer(&1, 10))
  end
end
