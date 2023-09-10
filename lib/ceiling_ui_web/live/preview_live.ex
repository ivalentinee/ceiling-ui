defmodule CeilingUIWeb.PreviewLive do
  use Phoenix.LiveView

  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUIWeb.Components.LEDsComponent
  alias Phoenix.PubSub

  @grid_size 600
  @line_width 8

  @impl true
  def render(assigns) do
    if assigns.config do
      ~H"""
      <div class="preview">
        <LEDsComponent.render
          line_width={@line_width}
          grid_multiplier={@grid_multiplier}
          config={@config}
          frame={@frame}
        />
      </div>
      """
    else
      ~H"""
      <div></div>
      """
    end
  end

  @impl true
  def mount(_params, _session, socket) do
    PubSub.subscribe(CeilingUI.PubSub, "lgbt_50")

    socket =
      socket
      |> assign(:line_width, @line_width)
      |> assign(:grid_multiplier, grid_multiplier(@grid_size))
      |> assign(:config, Config.get())
      |> assign(:frame, empty_frame())

    {:ok, socket}
  end

  @impl true
  def handle_info(%{lgbt_50: %{frame: %CompiledFrame{} = frame}}, socket) do
    {:noreply, assign(socket, :frame, frame)}
  end

  @impl true
  def handle_info(%{lgbt_50: _}, socket) do
    {:noreply, socket}
  end

  defp grid_multiplier(grid_size) do
    if config = Config.get() do
      biggest_dimension = max(config.width, config.height)
      grid_size / biggest_dimension
    else
      nil
    end
  end

  defp empty_frame do
    %CompiledFrame{lgbt_50_messages: [], lines: []}
  end
end
