defmodule CeilingUI.Runner.ZoneRunner.Render do
  alias CeilingUI.Config.Layout.Zone
  alias CeilingUI.LGBT50
  alias CeilingUI.Scenes.Scene
  alias CeilingUI.Runner.ZoneRunner

  def compile_frame_async(runner, generator, %Zone{} = zone, %Scene{} = scene, current_frame)
      when is_pid(runner) and is_atom(generator) do
    spawn(fn ->
      case compile_frame(generator, zone, scene, current_frame) do
        {:ok, next_frame} -> ZoneRunner.frame_ready(runner, next_frame)
        # NOTE: do nothing for now
        _ -> nil
      end
    end)
  end

  def stop(render) when is_pid(render) do
    Process.exit(render, :kill)
  end

  def compile_frame(generator, %Zone{} = zone, %Scene{} = scene, current_frame)
      when is_atom(generator) do
    :telemetry.span(
      [:ceiling_ui, :scene_runner, :compile_frame],
      %{},
      fn ->
        {:ok, frame} = generator.render(scene.generator, zone, current_frame)

        lgbt_50_message =
          frame.lines
          |> Enum.flat_map(fn line -> LGBT50.Encoder.leds_to_messages(line) end)
          |> LGBT50.Encoder.concat_messages()

        {{:ok, Map.put(frame, :lgbt_50_message, lgbt_50_message)}, %{}}
      end
    )
  end
end
