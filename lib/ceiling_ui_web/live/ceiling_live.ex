defmodule CeilingUIWeb.CeilingLive do
  # In Phoenix v1.6+ apps, the line is typically: use MyAppWeb, :live_view
  use Phoenix.LiveView

  def render(assigns) do
    ~H"""
    Hello!
    """
  end

  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
