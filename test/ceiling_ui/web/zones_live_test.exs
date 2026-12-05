defmodule CeilingUI.Web.ZonesLiveTest do
  use CeilingUIWeb.ConnCase
  import Phoenix.LiveViewTest

  alias CeilingUI.Runner
  alias CeilingUI.Runner.ZoneRunner
  alias CeilingUI.Scenes.Storage, as: SceneStorage

  test "Lists zones", %{conn: conn} do
    assert {:ok, _zones_live, html} = live(conn, "/")
    {:ok, document} = Floki.parse_document(html)

    assert [zone_list_container] = Floki.find(document, "#zones")

    zones = Floki.find(zone_list_container, ".zone")
    assert Enum.count(zones) == 2

    [zone_1 | _] = zones
    scenes = Floki.find(zone_1, ".scene")
    assert Enum.count(scenes) == 1
  end

  test "Sets and resets a scene", %{conn: conn} do
    Runner.subscribe()

    assert {:ok, zones_live, _html} = live(conn, "/")
    [scene | _] = SceneStorage.all()
    [zone | _] = zones()

    render_click(zones_live, "run", %{"zone" => zone.name, "scene" => scene.name})
    assert_receive %{zone: _zone_name, zone_state: %{scene: %{name: _scene_name}}}
    assert zone_state(zone.name).scene.name == scene.name

    render_click(zones_live, "stop", %{"zone" => zone.name})
    assert_receive %{zone: _zone_name, zone_state: %{scene: %{name: _scene_name}}}
    assert zone_state(zone.name).scene == nil
  end

  defp zones do
    %{layout: %{zones: zones}} = Application.get_env(:ceiling_ui, :config)
    zones
  end

  defp zone_state(zone_name) when is_binary(zone_name) do
    ZoneRunner.get_state(String.to_existing_atom(zone_name))
  end
end
