defmodule CeilingUI.Services.LGBT50.SceneRunner.Compiler do
  alias CeilingUI.Models.CompiledFrame
  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUI.Services.LGBT50.SceneRunner
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.FrameToLineLEDs
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler.LineLEDsToMessages

  def compile_frame_async(%Scene{} = scene, frame_index) when is_number(frame_index) do
    spawn(fn ->
      compiled_frame = compile_frame(scene, frame_index)
      SceneRunner.frame_ready(compiled_frame)
    end)
  end

  def stop(frame_compiler) when is_pid(frame_compiler) do
    Process.exit(frame_compiler, :kill)
  end

  def compile_frame(%Scene{} = scene, frame_index) when is_number(frame_index) do
    :telemetry.span(
      [:ceiling_ui, :scene_runner, :compile_frame],
      %{frame_index: frame_index},
      fn ->
        frame = Enum.at(scene.frames, frame_index)

        line_leds = FrameToLineLEDs.frame_to_line_leds(frame)

        line_messages =
          line_leds
          |> Enum.with_index()
          |> Enum.flat_map(fn {line, index} ->
            LineLEDsToMessages.leds_to_messages(line, index)
          end)

        full_message = build_full_message(line_messages)

        compiled_frame = %CompiledFrame{
          lines: line_leds,
          lgbt_50_messages: line_messages,
          lgbt_50_full_message: full_message
        }

        {compiled_frame, %{}}
      end
    )
  end

  def frame_timeout(%Scene{} = scene) do
    if scene.frame_timeout_ms do
      if scene.frame_timeout_ms > min_frame_timeout() do
        scene.frame_timeout_ms
      else
        min_frame_timeout()
      end
    else
      min_frame_timeout()
    end
  end

  defp min_frame_timeout,
    do: Config.get().min_frame_timeout

  defp build_full_message(lgbt_50_messages) when is_list(lgbt_50_messages) do
    lgbt_50_messages
    |> Enum.reverse()
    |> Enum.reduce(&++/2)
  end
end
