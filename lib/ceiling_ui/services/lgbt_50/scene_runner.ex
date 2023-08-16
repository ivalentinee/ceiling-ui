defmodule CeilingUI.Services.LGBT50.SceneRunner do
  use GenServer

  alias CeilingUI.Models.Scene
  alias CeilingUI.Services.LGBT50.SceneRunner.Compiler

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

  @impl true
  def handle_cast({:run, %Scene{} = scene}, _state) do
    compiled_scene = Compiler.compile_scene(scene)
    frame_index = 0
    frame_message_index = 0
    {:noreply, {compiled_scene, frame_index, frame_message_index}}
  end
end
