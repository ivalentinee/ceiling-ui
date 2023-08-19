defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler do
  alias CeilingUI.Models.CompiledScene
  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUI.Models.Scene
  alias CeilingUI.Models.Scene.Frame
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.LineLEDsToMessages

  def compile_scene(%Scene{} = scene) do
    compiled_frames = Enum.map(scene.frames, &compile_frame/1)

    %CompiledScene{
      name: scene.name,
      frame_timeout_ms: frame_timeout(scene),
      frames: compiled_frames
    }
  end

  defp compile_frame(%Frame{} = frame) do
    line_leds = FrameToLineLEDs.frame_to_line_leds(frame)

    line_messages =
      line_leds
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, index} ->
        LineLEDsToMessages.line_leds_to_messages(line, index)
      end)

    %CompiledFrame{
      lgbt_50_messages: line_messages
    }
  end

  defp frame_timeout(%Scene{} = scene) do
    if scene.frame_timeout_ms do
      if scene.frame_timeout_ms > min_frame_timeout() do
        scene.frame_timeout_ms
      else
        min_frame_timeout()
      end
    else
      default_frame_timeout()
    end
  end

  defp default_frame_timeout,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:default_frame_timeout]

  defp min_frame_timeout,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:min_frame_timeout]
end
