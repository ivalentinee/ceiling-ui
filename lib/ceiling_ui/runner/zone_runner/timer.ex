defmodule CeilingUI.Runner.ZoneRunner.Timer do
  use GenServer

  alias CeilingUI.Runner.ZoneRunner

  def start_link(runner, timeout) when is_pid(runner) and is_number(timeout) do
    GenServer.start_link(__MODULE__, {runner, timeout})
  end

  @impl true
  def init({runner, timeout}) when is_pid(runner) and is_number(timeout) do
    {:ok, {runner, timeout}}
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
  def handle_cast(:start, {runner, timeout}) do
    on_timeout(self(), timeout)
    {:noreply, {runner, timeout}}
  end

  @impl true
  def handle_info(:on_timeout, {runner, timeout}) do
    ZoneRunner.tick(runner)
    on_timeout(self(), timeout)
    {:noreply, {runner, timeout}}
  end
end
