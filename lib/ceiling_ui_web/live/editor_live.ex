defmodule CeilingUIWeb.EditorLive do
  use Phoenix.LiveView

  def render(assigns) do
    ~H"""
    Editor
    """
  end

  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
