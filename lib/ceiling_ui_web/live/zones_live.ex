defmodule CeilingUIWeb.ZonesLive do
  use CeilingUIWeb, :live_view

  alias CeilingUI.Runner
  alias CeilingUI.Scenes.Storage, as: SceneStorage

  def mount(_params, _session, socket) do
    zones =
      Enum.map(Runner.subscribe(), fn zone ->
        Map.merge(zone, %{show: true, show_preview: false})
      end)

    scenes = SceneStorage.all()

    socket =
      socket
      |> assign(:zones, zones)
      |> assign(:scenes, scenes)

    {:ok, socket}
  end

  def handle_event("show", %{"zone" => zone} = params, socket) do
    updated_zones = update_zone(socket.assigns.zones, zone, %{show: Map.get(params, "show")})
    {:noreply, assign(socket, :zones, updated_zones)}
  end

  def handle_event("show_preview", %{"zone" => zone} = params, socket) do
    updated_zones = update_zone(socket.assigns.zones, zone, %{show_preview: Map.get(params, "show_preview")})
    {:noreply, assign(socket, :zones, updated_zones)}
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
    {:noreply, assign(socket, :zones, update_zone(socket.assigns.zones, zone_name, new_state))}
  end

  defp update_zone(zones, zone_name, new_state) do
    index = Enum.find_index(zones, fn %{zone: %{name: name}} -> name == zone_name end)

    if !is_nil(index) do
      List.replace_at(zones, index, Map.merge(Enum.at(zones, index), new_state))
    else
      zones
    end
  end

  defp is_selected_scene(zone, scene) do
    zone.scene && zone.scene.name == scene.name
  end
end
