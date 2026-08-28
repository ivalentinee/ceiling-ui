defmodule CeilingUI.Player.SceneRunner.Compiler do
  alias CeilingUI.LGBT50
  alias CeilingUI.Player.SceneRunner
  alias CeilingUI.Player.SceneRunner.Compiler.Frame
  alias CeilingUI.Scenes.Scene

  def compile_frame_async(generator, %Scene{} = scene, current_frame) when is_atom(generator) do
    spawn(fn ->
      next_frame = compile_frame(generator, scene, current_frame)
      SceneRunner.frame_ready(next_frame)
    end)
  end

  def stop(frame_compiler) when is_pid(frame_compiler) do
    Process.exit(frame_compiler, :kill)
  end

  def compile_frame(generator, %Scene{} = scene, current_frame) when is_atom(generator) do
    :telemetry.span(
      [:ceiling_ui, :scene_runner, :compile_frame],
      %{},
      fn ->
        {leds_per_line, render_context} = generator.render(scene.generator, current_frame)

        line_messages =
          leds_per_line
          |> Enum.with_index()
          |> Enum.flat_map(fn {line, index} ->
            LGBT50.Encoder.leds_to_messages(line, index)
          end)

        full_message = concat_messages(line_messages)

        compiled_frame = %Frame{
          lines: leds_per_line,
          lgbt_50_message: full_message,
          render_context: render_context
        }

        {compiled_frame, %{}}
      end
    )
  end

  defp concat_messages(lgbt_50_messages) when is_list(lgbt_50_messages) do
    lgbt_50_messages
    |> Enum.reverse()
    |> Enum.reduce(&++/2)
  end
end
