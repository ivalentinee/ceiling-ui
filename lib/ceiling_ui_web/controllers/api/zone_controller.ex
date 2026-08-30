defmodule CeilingUIWeb.API.ZoneController do
  use CeilingUIWeb, :controller

  alias CeilingUI.Runner

  def index(conn, _params) do
    zones = Application.get_env(:ceiling_ui, :config).zones
    render(conn, :index, zones: zones)
  end

  def run(conn, %{"zone" => zone_name, "scene" => scene_name})
      when is_binary(zone_name) and is_binary(scene_name) do
    case Runner.run_scene(zone_name, scene_name) do
      :ok -> render(conn, :success, [])
      {:error, :not_found} -> conn |> put_status(404) |> render(:not_found)
    end
  end

  def stop(conn, %{"zone" => zone_name}) when is_binary(zone_name) do
    Runner.stop(zone_name)
    render(conn, :success, [])
  end
end
