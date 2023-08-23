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

  defp on_timeout(pid, timeout) when is_pid(pid) do
    Process.send_after(self(), :on_timeout, timeout)
  end

  @impl true
  def handle_cast(:start, timeout) do
    on_timeout(self(), timeout)
    {:noreply, timeout}
  end

  @impl true
  def handle_info(:on_timeout, timeout) do
    SceneRunner.run_next_frame()
    on_timeout(self(), timeout)
    {:noreply, timeout}
  end
end
