defmodule CeilingUIWeb.ZonesLive.Preview do
  use Phoenix.Component

  alias CeilingUI.Runner.ZoneRunner.Render.Frame

  embed_templates "preview.html"

  @subpixel_density 10

  defp subpixel(value_in_cm) do
    value_in_cm * @subpixel_density
  end

  defp led_x(line, led_index) do
    {x, _} = led_point(line, led_index)
    round(x)
  end

  defp led_y(line, led_index) do
    {_, y} = led_point(line, led_index)
    round(y)
  end

  defp led_rgb(nil, _line_index, _led_index), do: nil

  defp led_rgb(frame, line_index, led_index) do
    frame_line = Enum.at(frame.lines, line_index)
    Enum.at(frame_line.led_rgb, led_index)
  end

  defp hex_color(nil), do: "000000"

  defp hex_color(%Frame.Line.LEDRGB{r: r, g: g, b: b}) do
    color = "#{value_to_color(r)}#{value_to_color(g)}#{value_to_color(b)}"
    color
  end

  defp value_to_color(value) when is_integer(value) do
    String.pad_leading(Integer.to_string(value, 16), 2, "0")
  end

  defp led_point(line, led_index) do
    subpixel_start = {subpixel(line.geometry.start.x), subpixel(line.geometry.start.y)}
    subpixel_end = {subpixel(line.geometry.end.x), subpixel(line.geometry.end.y)}
    offset = subpixel(100 / line.led_per_m * led_index)
    point_at_offset(subpixel_start, subpixel_end, offset)
  end

  defp point_at_offset({x1, y1}, {x2, y2}, offset) do
    dx = x2 - x1
    dy = y2 - y1
    length = :math.sqrt(dx * dx + dy * dy)

    calculate_point({x1, y1}, {dx, dy}, length, offset)
  end

  defp calculate_point({x1, y1}, _deltas, length, _offset) when length == 0.0 do
    {x1 * 1.0, y1 * 1.0}
  end

  defp calculate_point({x1, y1}, {dx, dy}, length, offset) do
    t = offset / length
    {x1 + t * dx, y1 + t * dy}
  end
end
