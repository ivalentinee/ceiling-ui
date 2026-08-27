defmodule CeilingUIWeb.API.SceneController do
  use CeilingUIWeb, :controller

  alias CeilingUI.Contexts.Scenes

  def index(conn, _params) do
    scenes = Scenes.all()
    render(conn, :index, scenes: scenes)
  end

  def run(conn, %{"name" => scene_name}) when is_binary(scene_name) do
    case Scenes.run(scene_name) do
      :ok -> render(conn, :success, [])
      {:error, :not_found} -> render(conn, CeilingUIWeb.ErrorJSON, "404_page.json")
    end
  end

  def stop(conn, _params) do
    Scenes.stop()
    render(conn, :success, [])
  end

  def reload(conn, _params) do
    Scenes.load_all()
    render(conn, :success, [])
  end
end
