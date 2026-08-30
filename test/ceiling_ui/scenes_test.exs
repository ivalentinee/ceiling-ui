defmodule CeilingUI.ScenesTest do
  use CeilingUIWeb.ConnCase, async: false

  test "Gets all scenes", %{conn: conn} do
    conn = get(conn, ~p"/api/scenes")
    assert %{"scenes" => scenes} = json_response(conn, 200)
    assert 1 == Enum.count(scenes)
  end

  test "Gets a scene", %{conn: conn} do
    scene_file = read_scene_file!("basic_scene.toml")

    conn = get(conn, ~p"/api/scenes/basic scene")
    assert scene = text_response(conn, 200)
    assert scene_file == scene
  end

  test "Adds and removes a scene", %{conn: conn} do
    scene_file = read_scene_file!("samples/test_scene.toml")

    conn = get(conn, ~p"/api/scenes/test scene")
    assert json_response(conn, 404)

    conn =
      build_conn()
      |> put_req_header("content-type", "text/toml")
      |> post(~p"/api/scenes", scene_file)

    assert json_response(conn, 200)

    conn = get(conn, ~p"/api/scenes/test scene")
    assert scene = text_response(conn, 200)
    assert scene == scene_file

    conn = delete(conn, ~p"/api/scenes/test scene")
    assert json_response(conn, 200)

    conn = get(conn, ~p"/api/scenes/test scene")
    assert json_response(conn, 404)
  end

  defp read_scene_file!(filename) when is_binary(filename) do
    path = Path.join(Application.get_env(:ceiling_ui, :scene_path), filename)
    File.read!(path)
  end
end
