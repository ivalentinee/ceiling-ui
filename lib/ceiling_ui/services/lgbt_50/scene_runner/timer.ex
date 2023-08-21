defmodule CeilingUI.Services.LGBT50.SceneRunner.Timer do
  use GenServer

  alias CeilingUI.Services.LGBT50.SceneRunner

  def start_link(timeout) when is_number(timeout) do
    GenServer.start_link(__MODULE__, timeout)
  end

  @impl true
  def init(timeout) when is_number(timeout) do
    {:ok, timeout}
  end

  def start(pid) when is_pid(pid) do
    GenServer.cast(pid, :start)
  end

  def stop(pid) when is_pid(pid) do
    GenServer.stop(pid)
  end

  defp on_timeout(pid) when is_pid(pid) do
    GenServer.cast(pid, :on_timeout)
  end

  @impl true
  def handle_cast(:start, timeout) do
    on_timeout(self())
    {:noreply, timeout}
  end

  @impl true
  def handle_cast(:on_timeout, timeout) do
    :timer.sleep(timeout)
    SceneRunner.run_next_frame()
    on_timeout(self())
    {:noreply, timeout}
  end
end
