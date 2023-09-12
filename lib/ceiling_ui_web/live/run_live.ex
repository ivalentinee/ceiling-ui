defmodule CeilingUIWeb.RunLive do
  use CeilingUIWeb, :live_view

  alias CeilingUI.Contexts.LGBT50
  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUIWeb.Components.LEDsComponent

  @grid_size 600
  @line_width 8

  @impl true
  def mount(_params, _session, socket) do
    LGBT50.subscribe()
    Scenes.subscribe()

    socket =
      socket
      |> assign(:line_width, @line_width)
      |> assign(:grid_multiplier, grid_multiplier(@grid_size))
      |> assign(:config, LGBT50.config())
      |> assign(:scenes, Scenes.all())
      |> assign(:current_scene_name, Scenes.current_scene_name())
      |> assign(:frame, LGBT50.empty_frame())

    {:ok, socket}
  end

  @impl true
  def handle_event("run", %{"name" => scene_name}, socket) do
    Scenes.run(scene_name)
    {:noreply, socket}
  end

  @impl true
  def handle_event("stop", _params, socket) do
    Scenes.stop()
    {:noreply, socket}
  end

  @impl true
  def handle_event("reload", _params, socket) do
    Scenes.load_all()
    {:noreply, socket}
  end

  @impl true
  def handle_info(%{lgbt_50: %{frame: %CompiledFrame{} = frame}}, socket) do
    {:noreply, assign(socket, :frame, frame)}
  end

  @impl true
  def handle_info(%{lgbt_50: _}, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_info(%{scenes: %{run: scene_name}}, socket) do
    {:noreply, assign(socket, :current_scene_name, scene_name)}
  end

  @impl true
  def handle_info(%{scenes: :stop}, socket) do
    {:noreply, assign(socket, :current_scene_name, nil)}
  end

  @impl true
  def handle_info(%{scenes: :loaded}, socket) do
    {:noreply, assign(socket, :scenes, Scenes.all())}
  end

  @impl true
  def handle_info(%{scenes: _}, socket) do
    {:noreply, socket}
  end

  defp grid_multiplier(grid_size) do
    if config = LGBT50.config() do
      biggest_dimension = max(config.width, config.height)
      grid_size / biggest_dimension
    else
      nil
    end
  end
end
