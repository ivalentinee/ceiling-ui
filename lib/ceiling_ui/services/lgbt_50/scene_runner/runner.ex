defmodule CeilingUI.Services.LGBT50.SceneRunner.Runner do
  alias CeilingUI.Models.CompiledScene
  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUI.Services.LGBT50.Player
  alias CeilingUI.Services.LGBT50.SceneRunner
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler
  alias CeilingUI.Services.LGBT50.SceneRunner.Timer
  alias CeilingUI.Services.LGBT50.Transmitter

  @transmitter Application.compile_env(:ceiling_ui, :lgbt_50_transmitter, Transmitter)

  def initialize(%Scene{} = scene) do
    if Config.get() do
      compiled_scene = Compiler.compile_scene(scene)
      frame_index = 0
      {:ok, timer} = Timer.start_link(compiled_scene.frame_timeout_ms)

      state = {compiled_scene, frame_index, timer}

      SceneRunner.run_frame(frame_index)

      if Enum.count(compiled_scene.frames) > 1 do
        Timer.start(timer)
      end

      state
    end
  end

  def stop(nil), do: nil

  def stop({_compiled_scene, _frame_index, timer}) do
    Timer.stop(timer)
    @transmitter.clear()
    Player.clear()
  end

  def run_frame(%CompiledScene{} = compiled_scene, frame_index) do
    frame = Enum.at(compiled_scene.frames, frame_index)

    if frame do
      frame_message = build_frame_message(frame)
      @transmitter.send_message(frame_message)
      @transmitter.commit()
      Player.put_frame(frame)
    end
  end

  def run_next_frame(%CompiledScene{} = compiled_scene, frame_index) do
    next_frame_index = next_frame_index(compiled_scene, frame_index)
    SceneRunner.run_frame(next_frame_index)
    next_frame_index
  end

  defp build_frame_message(%CompiledFrame{lgbt_50_messages: lgbt_50_messages}) do
    lgbt_50_messages
    |> Enum.reverse()
    |> Enum.reduce(&++/2)
  end

  defp next_frame_index(%CompiledScene{frames: frames}, frame_index) do
    cond do
      Enum.count(frames) <= 1 -> nil
      frame_index + 1 >= Enum.count(frames) -> 0
      true -> frame_index + 1
    end
  end
end
