defmodule CeilingUI.Services.LGBT50.Transmitter do
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    {:ok, nil}
  end

  def send_message(message) when is_list(message) do
    GenServer.cast(__MODULE__, {:send_message, message})
  end

  def commit do
    GenServer.cast(__MODULE__, :commit)
  end

  @impl true
  def handle_cast({:send_message, message}, _state) do
    IO.puts("sending message: '#{inspect(message)}'")
    {:noreply, nil}
  end

  @impl true
  def handle_cast(:commit, _state) do
    IO.puts("commiting")
    {:noreply, nil}
  end
end
