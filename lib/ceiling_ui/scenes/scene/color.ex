defmodule CeilingUI.Scenes.Scene.Color do
  @color_regex ~r/#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})/

  def parse(color_string) do
    with [_, r_string, g_string, b_string] <- Regex.run(@color_regex, color_string),
         {r, _} <- Integer.parse(r_string, 16),
         {g, _} <- Integer.parse(g_string, 16),
         {b, _} <- Integer.parse(b_string, 16) do
      {:ok, r, g, b}
    else
      _ -> :error
    end
  end
end
