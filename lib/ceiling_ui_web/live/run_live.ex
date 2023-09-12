defmodule CeilingUIWeb.RunLive do
  use CeilingUIWeb, :live_view
  use CeilingUIWeb.Live.Back

  alias CeilingUI.Contexts.LGBT50
  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUIWeb.Components.LEDsComponent

  @impl true
  def mount(_params, _session, socket) do
    LGBT50.subscribe()
    Scenes.subscribe()

    socket =
      socket
      |> assign(:scenes, Scenes.all())
      |> assign(:current_scene_name, Scenes.current_scene_name())
      |> assign(:frame, LGBT50.empty_frame())
      |> assign(:led_component_assigns, LEDsComponent.assigns())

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
end
