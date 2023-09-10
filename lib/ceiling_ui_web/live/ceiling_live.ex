defmodule CeilingUIWeb.CeilingLive do
  use Phoenix.LiveView

  def render(assigns) do
    ~H"""
    <div>
      <button phx-click="go_to_editor">Editor</button>
      <button phx-click="go_to_preview">Preview</button>
    </div>
    """
  end

  def handle_event("go_to_editor", _value, socket) do
    IO.puts("hehe!!!")
    {:noreply, push_navigate(socket, to: "/editor")}
  end

  def handle_event("go_to_preview", _value, socket) do
    {:noreply, push_navigate(socket, to: "/preview")}
  end

  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
