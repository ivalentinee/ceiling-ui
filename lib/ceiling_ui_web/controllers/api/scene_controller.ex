defmodule CeilingUIWeb.API.SceneController do
  use CeilingUIWeb, :controller

  alias CeilingUI.Scenes.Storage, as: SceneStorage

  def index(conn, _params) do
    scenes = SceneStorage.all()
    render(conn, :index, scenes: scenes)
  end

  def get(conn, %{"name" => name}) when is_binary(name) do
    case SceneStorage.get_file(name) do
      {:ok, scene} -> text(conn, scene)
      _ -> conn |> put_status(404) |> render(:not_found)
    end
  end

  def add(conn, _) do
    with {:ok, body, _} <- read_body(conn),
         {:ok, _scene} <- SceneStorage.write(body, scene_file_type(conn)) do
      render(conn, :success)
    else
      error -> render(conn, :error, %{error: error})
    end
  end

  def remove(conn, %{"name" => name}) do
    case SceneStorage.remove(name) do
      {:ok, _scene} -> render(conn, :success)
      {:error, error} -> render(conn, :error, %{error: error})
    end
  end

  defp scene_file_type(conn) do
    case get_req_header(conn, "content-type") do
      ["text/toml"] -> "toml"
      ["application/json"] -> "json"
      _ -> "json"
    end
  end
end
