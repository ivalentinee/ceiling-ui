defmodule CeilingUI.Services.LGBT50.SceneRunner do
  use GenServer

  alias CeilingUI.Models.CompiledScene
  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.SceneRunner.Runner

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, nil}
  end

  def run_scene(%Scene{} = scene), do: GenServer.cast(__MODULE__, {:run, scene})
  def stop, do: GenServer.cast(__MODULE__, :stop)
  def run_next_frame, do: GenServer.cast(__MODULE__, :run_next_frame)

  def run_frame(frame_index) when is_number(frame_index),
    do: GenServer.cast(__MODULE__, {:run_frame, frame_index})

  def run_frame(frame_index) when is_nil(frame_index), do: nil

  def current_scene_name, do: GenServer.call(__MODULE__, :current_scene_name)

  @impl true
  def handle_cast({:run, %Scene{} = scene}, state) do
    Runner.stop(state)
    state = Runner.initialize(scene)
    {:noreply, state}
  end

  @impl true
  def handle_cast(:stop, state) do
    Runner.stop(state)
    {:noreply, nil}
  end

  @impl true
  def handle_cast(
        {:run_frame, frame_index},
        {%CompiledScene{} = compiled_scene, _frame_index, timer}
      ) do
    Runner.run_frame(compiled_scene, frame_index)
    {:noreply, {compiled_scene, frame_index, timer}}
  end

  @impl true
  def handle_cast(:run_next_frame, {%CompiledScene{} = compiled_scene, frame_index, timer}) do
    next_frame_index = Runner.run_next_frame(compiled_scene, frame_index)
    {:noreply, {compiled_scene, next_frame_index, timer}}
  end

  @impl true
  def handle_call(:current_scene_name, _from, {%CompiledScene{} = compiled_scene, _, _} = state) do
    {:reply, compiled_scene.name, state}
  end

  @impl true
  def handle_call(:current_scene_name, _from, state), do: {:reply, nil, state}
end
