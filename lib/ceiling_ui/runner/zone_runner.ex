defmodule CeilingUI.Runner.ZoneRunner do
  use GenServer

  alias CeilingUI.Scenes.Scene
  alias __MODULE__.Render
  alias __MODULE__.State
  alias __MODULE__.Timer
  alias CeilingUI.Config.Layout.Zone
  alias CeilingUI.Runner.PubSub

  def start_link(name, %Zone{} = zone) when is_atom(name) do
    GenServer.start_link(__MODULE__, zone, name: name)
  end

  @impl true
  def init(%Zone{} = zone) do
    {:ok, State.blank_state(%{zone: zone})}
  end

  def run_scene(pid, %Scene{} = scene) when is_pid(pid) or is_atom(pid),
    do: GenServer.cast(pid, {:run_scene, scene})

  def tick(pid) when is_pid(pid) or is_atom(pid), do: GenServer.cast(pid, :tick)

  def frame_ready(pid, %Render.Frame{} = frame) when is_pid(pid) or is_atom(pid),
    do: GenServer.cast(pid, {:frame_ready, frame})

  def stop(pid) when is_pid(pid) or is_atom(pid), do: GenServer.cast(pid, :stop)

  def get_state(pid) when is_pid(pid) or is_atom(pid),
    do: GenServer.call(pid, :get_state)

  @impl true
  def handle_cast({:run_scene, %Scene{} = scene}, state) do
    new_state =
      state
      |> reset()
      |> State.build_state_from_scene(scene)

    {:ok, timer} = Timer.start_link(self(), State.frame_timeout(scene))
    {:ok, first_frame} = Render.compile_frame(new_state.generator, new_state.zone, scene, nil)
    :ok = Timer.start(timer)

    PubSub.broadcast(%{zone: state.zone.name, zone_state: new_state})

    {
      :noreply,
      new_state
      |> Map.put(:timer, timer)
      |> Map.put(:frame, first_frame)
    }
  end

  @impl true
  def handle_cast(:tick, %State{} = state) do
    if state.frame, do: display_frame(state.frame)

    if state.render && Process.alive?(state.render) do
      {:noreply, state}
    else
      render =
        Render.compile_frame_async(
          self(),
          state.generator,
          state.zone,
          state.scene,
          state.frame
        )

      new_state = Map.put(state, :render, render)
      PubSub.broadcast(%{zone: state.zone.name, zone_state: new_state})
      {:noreply, new_state}
    end
  end

  @impl true
  def handle_cast({:frame_ready, %Render.Frame{} = frame}, %State{} = state) do
    new_state =
      state
      |> Map.put(:frame, frame)
      |> Map.put(:render, nil)

    {:noreply, new_state}
  end

  @impl true
  def handle_cast(:stop, %State{} = state) do
    {:noreply, reset(state)}
  end

  @impl true
  def handle_cast(_event, nil), do: {:noreply, nil}

  @impl true
  def handle_call(:get_state, _from, state) do
    {:reply, state, state}
  end

  defp display_frame(%Render.Frame{} = compiled_frame) do
    transmitter().send_message(compiled_frame.lgbt_50_message)
    transmitter().commit()
  end

  defp reset(%State{} = state) do
    if is_pid(state.timer), do: Timer.stop(state.timer)
    if is_pid(state.render), do: Render.stop(state.render)

    blank_state = State.blank_state(state)
    PubSub.broadcast(%{zone: state.zone.name, zone_state: blank_state})
    blank_state
  end

  defp transmitter do
    Application.get_env(:ceiling_ui, :lgbt_50_transmitter)
  end
end
