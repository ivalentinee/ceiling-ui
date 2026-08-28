defmodule CeilingUI.Generators.Shared.Offset do
  def offset(%{offset: offset, offset_unit: "led"}, led_rgb)
      when is_number(offset) and offset > 0 and is_list(led_rgb) do
    split_at = Enum.count(led_rgb) - offset
    {head, tail} = Enum.split(led_rgb, split_at)
    tail ++ head
  end

  def offset(%{offset: offset, offset_unit: "percent"}, led_rgb)
      when is_number(offset) and is_list(led_rgb) do
    # NOTE: percent-based offset is not implemented
    led_rgb
  end

  def offset(offset_params, led_rgb) when is_map(offset_params) do
    led_rgb
  end
end
