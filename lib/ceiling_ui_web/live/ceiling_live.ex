defmodule CeilingUIWeb.CeilingLive do
  use Phoenix.LiveView

  def render(assigns) do
    ~H"""
    <div class="p-3">
      <h1 class="text-4xl mb-3">Ceiling UI</h1>
      <button class="btn btn-blue" phx-click="go_to_editor">Edit</button>
      <button class="btn btn-blue" phx-click="go_to_run">Run</button>
    </div>
    """
  end

  def handle_event("go_to_editor", _value, socket) do
    {:noreply, push_navigate(socket, to: "/editor")}
  end

  def handle_event("go_to_run", _value, socket) do
    {:noreply, push_navigate(socket, to: "/run")}
  end

  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
