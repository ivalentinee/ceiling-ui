defmodule CeilingUI.Services.LGBT50.Player do
  use GenServer

  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias Phoenix.PubSub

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
    PubSub.broadcast(CeilingUI.PubSub, "lgbt_50", %{lgbt_50: %{frame: frame}})
    {:noreply, frame}
  end

  @impl true
  def handle_cast(:clear, _frame) do
    PubSub.broadcast(CeilingUI.PubSub, "lgbt_50", %{lgbt_50: %{frame: empty_frame()}})
    {:noreply, nil}
  end

  defp empty_frame do
    %CompiledFrame{lgbt_50_messages: [], lines: []}
  end
end
