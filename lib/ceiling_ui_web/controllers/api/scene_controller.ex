defmodule CeilingUIWeb.API.SceneController do
  use CeilingUIWeb, :controller

  alias CeilingUI.Player
  alias CeilingUI.Scenes.Storage

  def index(conn, _params) do
    scenes = Storage.all()
    render(conn, :index, scenes: scenes)
  end

  def run(conn, %{"name" => scene_name}) when is_binary(scene_name) do
    case Player.run(scene_name) do
      :ok -> render(conn, :success, [])
      {:error, :not_found} -> render(conn, CeilingUIWeb.ErrorJSON, "404_page.json")
    end
  end

  def stop(conn, _params) do
    Player.stop()
    render(conn, :success, [])
  end

  def reload(conn, _params) do
    Storage.load_all()
    render(conn, :success, [])
  end
end
