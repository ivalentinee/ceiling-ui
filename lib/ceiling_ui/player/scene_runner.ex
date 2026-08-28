defmodule CeilingUI.Player.SceneRunner do
  use GenServer

  alias CeilingUI.Scenes.Scene
  # alias __MODULE__.Preview
  alias __MODULE__.Compiler
  alias __MODULE__.State
  alias __MODULE__.Timer

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, nil}
  end

  def run_scene(%Scene{} = scene), do: GenServer.cast(__MODULE__, {:run_scene, scene})
  def tick, do: GenServer.cast(__MODULE__, :tick)

  def frame_ready(%Compiler.Frame{} = frame),
    do: GenServer.cast(__MODULE__, {:frame_ready, frame})

  def stop, do: GenServer.cast(__MODULE__, :stop)
  def current_scene_name, do: GenServer.call(__MODULE__, :current_scene_name)

  @impl true
  def handle_cast({:run_scene, %Scene{} = scene}, state) do
    if state, do: reset(state.timer)

    {:ok, timer} = Timer.start_link(State.frame_timeout(scene))

    new_state = State.build_state_from_scene(scene, timer)
    first_frame = Compiler.compile_frame(new_state.generator, scene, nil)
    Timer.start(timer)

    {:noreply, Map.put(new_state, :frame, first_frame)}
  end

  @impl true
  def handle_cast(:tick, %State{} = state) do
    if state.frame, do: display_frame(state.frame)

    if state.frame_compiler && Process.alive?(state.frame_compiler) do
      {:noreply, state}
    else
      frame_compiler = Compiler.compile_frame_async(state.generator, state.scene, state.frame)
      new_state = Map.put(state, :frame_compiler, frame_compiler)
      {:noreply, new_state}
    end
  end

  @impl true
  def handle_cast({:frame_ready, %Compiler.Frame{} = frame}, %State{} = state) do
    new_state =
      state
      |> Map.put(:frame, frame)
      |> Map.put(:frame_compiler, nil)

    {:noreply, new_state}
  end

  @impl true
  def handle_cast(:stop, %State{} = state) do
    reset(state.timer)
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

  defp display_frame(%Compiler.Frame{} = compiled_frame) do
    transmitter().send_message(compiled_frame.lgbt_50_message)
    transmitter().commit()
    # Preview.put_frame(compiled_frame)
  end

  defp reset(timer) when is_pid(timer) do
    Timer.stop(timer)
    transmitter().clear()
    # Preview.clear()
  end

  defp transmitter do
    Application.get_env(:ceiling_ui, :lgbt_50_transmitter)
  end
end
