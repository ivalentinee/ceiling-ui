defmodule CeilingUI.Generators.Collection.Frames.Render do
  alias CeilingUI.Generators.Collection.Frames.Data
  alias CeilingUI.Generators.Shared.Colors
  alias CeilingUI.Player.SceneRunner.Compiler

  def render(%Data{frames: frames} = data, current_frame) do
    frame_index = get_next_frame_index(data, current_frame)
    scene_frame = Enum.at(frames, frame_index)

    layout_lines = Application.get_env(:ceiling_ui, :config).layout.lines

    leds_per_line =
      layout_lines
      |> Enum.with_index()
      |> Enum.map(&with_scene_frame_line(&1, scene_frame.lines))
      |> Enum.map(&Colors.leds_by_colors/1)

    render_context = %{frame_index: frame_index}
    {leds_per_line, render_context}
  end

  defp with_scene_frame_line({layout_line, index}, scene_frame_lines) do
    {layout_line, Enum.at(scene_frame_lines, index)}
  end

  defp get_next_frame_index(_, nil), do: 0

  defp get_next_frame_index(%Data{frames: frames}, %Compiler.Frame{
         render_context: %{frame_index: frame_index}
       })
       when is_number(frame_index) do
    cond do
      Enum.count(frames) <= 1 -> 0
      frame_index + 1 >= Enum.count(frames) -> 0
      true -> frame_index + 1
    end
  end
end
