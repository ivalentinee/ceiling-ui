defmodule CeilingUIWeb.PreviewLive do
  use Phoenix.LiveView

  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUIWeb.PreviewLive.LinesComponent

  @grid_size 500
  @line_width 8

  def render(assigns) do
    if assigns.config do
      ~H"""
      <LinesComponent.render
        line_width={@line_width}
        grid_multiplier={@grid_multiplier}
        config={@config}
      />
      """
    else
      ~H"""
      <div></div>
      """
    end
  end

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:line_width, @line_width)
      |> assign(:grid_multiplier, grid_multiplier(@grid_size))
      |> assign(:config, Config.get())

    {:ok, socket}
  end

  defp grid_multiplier(grid_size) do
    if config = Config.get() do
      biggest_dimension = max(config.width, config.height)
      grid_size / biggest_dimension
    else
      nil
    end
  end
end
