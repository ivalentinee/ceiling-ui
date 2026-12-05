defmodule CeilingUIWeb.ZonesLive do
  use CeilingUIWeb, :live_view

  alias CeilingUI.Runner
  alias CeilingUI.Scenes.Storage, as: SceneStorage

  def mount(_params, _session, socket) do
    zones = Runner.subscribe()
    scenes = SceneStorage.all()

    socket =
      socket
      |> assign(:zones, zones)
      |> assign(:scenes, scenes)

    {:ok, socket}
  end

  def handle_event("run", %{"zone" => zone, "scene" => scene}, socket) do
    Runner.run_scene(zone, scene)
    {:noreply, socket}
  end

  def handle_event("stop", %{"zone" => zone}, socket) do
    Runner.stop(zone)
    {:noreply, socket}
  end

  def handle_info(%{zone: zone_name, zone_state: new_state}, socket) do
    {:noreply, assign(socket, :zones, replace_zone_state(socket.assigns.zones, zone_name, new_state))}
  end

  defp replace_zone_state(zones, zone_name, new_state) do
    index = Enum.find_index(zones, fn %{zone: %{name: name}} -> name == zone_name end)

    if !is_nil(index) do
      List.replace_at(zones, index, new_state)
    else
      zones
    end
  end

  defp is_selected_scene(zone, scene) do
    zone.scene && zone.scene.name == scene.name
  end
end
