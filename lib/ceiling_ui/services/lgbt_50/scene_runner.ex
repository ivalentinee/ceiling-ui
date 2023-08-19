defmodule CeilingUI.Services.LGBT50.SceneRunner do
  use GenServer

  alias CeilingUI.Models.CompiledScene
  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler

  @transmitter Application.compile_env(
                 :ceiling_ui,
                 :lgbt_50_transmitter,
                 CeilingUI.Services.LGBT50.Transmitter
               )

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, nil}
  end

  def run_scene(%Scene{} = scene) do
    GenServer.cast(__MODULE__, {:run, scene})
  end

  defp run_frame do
    GenServer.cast(__MODULE__, :run_frame)
  end

  defp run_next_frame(%CompiledScene{frames: frames} = compiled_scene, frame_index)
       when is_integer(frame_index) do
    cond do
      Enum.count(frames) <= 1 ->
        {:noreply, {compiled_scene, 0}}

      frame_index >= Enum.count(frames) ->
        {:noreply, {compiled_scene, 0}, compiled_scene.frame_timeout_ms}

      true ->
        {:noreply, {compiled_scene, frame_index + 1}, compiled_scene.frame_timeout_ms}
    end
  end

  @impl true
  def handle_cast({:run, %Scene{} = scene}, _state) do
    compiled_scene = Compiler.compile_scene(scene)
    frame_index = 0
    run_frame()
    {:noreply, {compiled_scene, frame_index}}
  end

  @impl true
  def handle_cast(:run_frame, {%CompiledScene{} = compiled_scene, frame_index}) do
    frame = Enum.at(compiled_scene.frames, frame_index)

    if frame do
      frame_message =
        frame.lgbt_50_messages
        |> Enum.reverse()
        |> Enum.reduce(&++/2)

      @transmitter.send_message(frame_message)
      @transmitter.commit()

      run_next_frame(compiled_scene, frame_index)
    else
      {:noreply, {compiled_scene, frame_index}}
    end
  end

  @impl true
  def handle_info(:timeout, {%CompiledScene{} = compiled_scene, frame_index}) do
    run_frame()
    {:noreply, {%CompiledScene{} = compiled_scene, frame_index}}
  end
end
