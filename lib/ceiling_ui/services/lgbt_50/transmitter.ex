defmodule CeilingUI.Services.LGBT50.Transmitter do
  use GenServer

  alias CeilingUI.Services.LGBT50.Config

  @commit_message ~c"C"
  @clear_message ~c"E"

  def start_link(_) do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_) do
    if is_nil(lgbt_50_device_path()) do
      {:ok, nil}
    else
      :file.open(lgbt_50_device_path(), [:raw, :write])
    end
  end

  def send_message(message) when is_list(message),
    do: GenServer.cast(__MODULE__, {:send_message, message})

  def commit, do: GenServer.cast(__MODULE__, :commit)
  def clear, do: GenServer.cast(__MODULE__, :clear)

  @impl true
  def handle_cast({:send_message, message}, device_descriptor) when is_list(message) do
    if device_descriptor do
      :telemetry.span(
        [:ceiling_ui, :transmitter, :send_message],
        %{},
        fn ->
          result = :file.write(device_descriptor, message)
          {result, %{}}
        end
      )
    end

    {:noreply, device_descriptor}
  end

  @impl true
  def handle_cast(:commit, device_descriptor) do
    if device_descriptor, do: :file.write(device_descriptor, @commit_message)
    {:noreply, device_descriptor}
  end

  @impl true
  def handle_cast(:clear, device_descriptor) do
    if device_descriptor, do: :file.write(device_descriptor, @clear_message)
    {:noreply, device_descriptor}
  end

  defp lgbt_50_device_path do
    if Config.get() do
      Config.get().device_path
    else
      nil
    end
  end
end
