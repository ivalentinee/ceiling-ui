defmodule CeilingUI.Test.Services.LGBT50.Transmitter do
  use Agent

  @wait_timeout 500

  def start_link(pid) when is_pid(pid) do
    Agent.start_link(fn -> pid end, name: __MODULE__)
  end

  def send_to do
    Agent.get(__MODULE__, & &1)
  end

  def send_message(message) when is_list(message) do
    send(send_to(), {:lgbt_50_message, message})
  end

  def commit do
    send(send_to(), :lgbt_50_commit)
  end

  def clear do
    # do nothing
  end

  def wait_for_commit(prev_message \\ ~c"") do
    receive do
      {:lgbt_50_message, message} when is_list(message) ->
        wait_for_commit(prev_message ++ message)

      :lgbt_50_commit ->
        {:ok, prev_message}
    after
      @wait_timeout -> {:error, :timeout}
    end
  end
end
