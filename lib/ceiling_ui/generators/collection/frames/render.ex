defmodule CeilingUI.Generators.Collection.Frames.Render do
  alias CeilingUI.Config.Layout.Zone
  alias CeilingUI.Generators.Collection.Frames.Data
  alias CeilingUI.Generators.Shared.Colors
  alias CeilingUI.Runner.ZoneRunner.Render.Frame

  def render(%Data{frames: frames} = data, %Zone{lines: layout_lines}, current_frame) do
    frame_index = get_next_frame_index(data, current_frame)
    scene_frame = Enum.at(frames, frame_index)

    rendered_lines =
      layout_lines
      |> Enum.with_index()
      |> Enum.map(&with_scene_frame_line(&1, scene_frame.lines))
      |> Enum.map(&Colors.leds_by_colors/1)

    render_context = %{frame_index: frame_index}
    frame = %Frame{lines: rendered_lines, render_context: render_context}
    {:ok, frame}
  end

  defp with_scene_frame_line({%Zone.Line{} = layout_line, line_index}, scene_frame_lines) do
    {layout_line, Enum.at(scene_frame_lines, line_index)}
  end

  defp get_next_frame_index(_, nil), do: 0

  defp get_next_frame_index(%Data{frames: frames}, %Frame{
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
