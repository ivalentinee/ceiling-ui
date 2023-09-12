defmodule CeilingUI.Services.LGBT50.Player do
  use GenServer

  alias CeilingUI.Contexts.LGBT50
  alias CeilingUI.Models.CompiledScene.CompiledFrame

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, nil}
  end

  def put_frame(%CompiledFrame{} = frame),
    do: GenServer.cast(__MODULE__, {:put_frame, frame})

  def clear, do: GenServer.cast(__MODULE__, :clear)

  @impl true
  def handle_cast({:put_frame, frame}, _previous_frame) do
    LGBT50.broadcast(%{lgbt_50: %{frame: frame}})
    {:noreply, frame}
  end

  @impl true
  def handle_cast(:clear, _frame) do
    LGBT50.broadcast(%{lgbt_50: %{frame: LGBT50.empty_frame()}})
    {:noreply, nil}
  end
end
