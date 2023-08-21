defmodule CeilingUI.Services.LGBT50.SceneRunner do
  use GenServer

  alias CeilingUI.Models.CompiledScene
  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler
  alias CeilingUI.Services.LGBT50.SceneRunner.Timer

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

  def run_next_frame do
    GenServer.cast(__MODULE__, :run_next_frame)
  end

  defp run_frame(frame_index) when is_number(frame_index) do
    GenServer.cast(__MODULE__, {:run_frame, frame_index})
  end

  defp run_frame(frame_index) when is_nil(frame_index), do: nil

  @impl true
  def handle_cast({:run, %Scene{} = scene}, state) do
    stop_timer(state)

    compiled_scene = Compiler.compile_scene(scene)
    frame_index = 0
    {:ok, timer} = Timer.start_link(compiled_scene.frame_timeout_ms)
    state = {compiled_scene, frame_index, timer}
    run_frame(frame_index)

    if Enum.count(compiled_scene.frames) > 1 do
      Timer.start(timer)
      {:noreply, state}
    else
      {:noreply, state}
    end
  end

  @impl true
  def handle_cast(
        {:run_frame, frame_index},
        {%CompiledScene{} = compiled_scene, _frame_index, timer}
      ) do
    frame = Enum.at(compiled_scene.frames, frame_index)

    if frame do
      frame_message =
        frame.lgbt_50_messages
        |> Enum.reverse()
        |> Enum.reduce(&++/2)

      @transmitter.send_message(frame_message)
      @transmitter.commit()
    end

    {:noreply, {compiled_scene, frame_index, timer}}
  end

  @impl true
  def handle_cast(:run_next_frame, {%CompiledScene{} = compiled_scene, frame_index, timer}) do
    next_frame_index = next_frame_index(compiled_scene, frame_index)
    run_frame(next_frame_index)
    {:noreply, {%CompiledScene{} = compiled_scene, next_frame_index, timer}}
  end

  defp next_frame_index(%CompiledScene{frames: frames}, frame_index) do
    cond do
      Enum.count(frames) <= 1 -> nil
      frame_index + 1 >= Enum.count(frames) -> 0
      true -> frame_index + 1
    end
  end

  defp stop_timer(state) do
    case state do
      {_previous_scene, _frame_number, timer} -> Timer.stop(timer)
      nil -> nil
    end
  end
end
