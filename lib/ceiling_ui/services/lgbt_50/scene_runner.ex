defmodule CeilingUI.Services.LGBT50.SceneRunner do
  use GenServer

  alias CeilingUI.Models.CompiledFrame
  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUI.Services.LGBT50.Player
  alias CeilingUI.Services.LGBT50.SceneRunner
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler
  alias CeilingUI.Services.LGBT50.SceneRunner.State
  alias CeilingUI.Services.LGBT50.SceneRunner.Timer
  alias CeilingUI.Services.LGBT50.Transmitter

  @transmitter Application.compile_env(:ceiling_ui, :lgbt_50_transmitter, Transmitter)

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, nil}
  end

  def run_scene(%Scene{} = scene), do: GenServer.cast(__MODULE__, {:run_scene, scene})
  def tick, do: GenServer.cast(__MODULE__, :tick)
  def frame_ready(%CompiledFrame{} = frame), do: GenServer.cast(__MODULE__, {:frame_ready, frame})
  def stop, do: GenServer.cast(__MODULE__, :stop)
  def current_scene_name, do: GenServer.call(__MODULE__, :current_scene_name)

  @impl true
  def handle_cast({:run_scene, %Scene{} = scene}, state) do
    if Config.get() do
      if state, do: stop(state.timer)
      {:ok, timer} = Timer.start_link(Compiler.frame_timeout(scene))

      current_time = System.monotonic_time()
      first_frame = Compiler.compile_frame(scene, 0)

      new_state = %State{
        scene: scene,
        current_frame: first_frame,
        next_frame: first_frame,
        frame_index: 0,
        timer: timer,
        frame_compiler: nil,
        frame_displayed_at: current_time
      }

      SceneRunner.tick()

      if animated?(scene) do
        Timer.start(timer)
      end

      {:noreply, new_state}
    else
      {:noreply, state}
    end
  end

  @impl true
  def handle_cast(:tick, %State{} = state) do
    next_frame_index = get_next_frame_index(state.scene, state.frame_index)

    if state.frame_compiler, do: Compiler.stop(state.frame_compiler)

    new_state =
      state
      |> Map.put(:next_frame, nil)
      |> Map.put(:frame_index, next_frame_index)
      |> Map.put(
        :frame_compiler,
        Compiler.compile_frame_async(state.scene, next_frame_index)
      )

    if state.next_frame do
      display_frame(state.next_frame)
      current_time = System.monotonic_time()
      display_time = current_time - state.frame_displayed_at

      :telemetry.execute(
        [:ceiling_ui, :scene_runner, :display_frame],
        %{duration: display_time},
        %{}
      )

      {:noreply,
       new_state
       |> Map.put(:current_frame, state.next_frame)
       |> Map.put(:frame_displayed_at, current_time)}
    else
      {:noreply, new_state}
    end
  end

  @impl true
  def handle_cast({:frame_ready, %CompiledFrame{} = frame}, %State{} = state) do
    {:noreply, Map.put(state, :next_frame, frame)}
  end

  @impl true
  def handle_cast(:stop, %State{} = state) do
    stop(state.timer)
    {:noreply, nil}
  end

  @impl true
  def handle_cast(_event, nil), do: {:noreply, nil}

  @impl true
  def handle_call(:current_scene_name, _from, %State{scene: scene} = state) do
    {:reply, scene.name, state}
  end

  @impl true
  def handle_call(:current_scene_name, _from, nil), do: {:reply, nil, nil}

  defp display_frame(%CompiledFrame{} = compiled_frame) do
    @transmitter.send_message(compiled_frame.lgbt_50_full_message)
    @transmitter.commit()
    Player.put_frame(compiled_frame)
  end

  defp get_next_frame_index(%Scene{frames: frames}, frame_index) when is_number(frame_index) do
    cond do
      Enum.count(frames) <= 1 -> 0
      frame_index + 1 >= Enum.count(frames) -> 0
      true -> frame_index + 1
    end
  end

  defp stop(timer) when is_pid(timer) do
    Timer.stop(timer)
    @transmitter.clear()
    Player.clear()
  end

  defp animated?(%Scene{} = scene) do
    Enum.count(scene.frames) > 1
  end
end
