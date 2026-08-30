defmodule CeilingUIWeb.ConnCase do
  @moduledoc """
  This module defines the test case to be used by
  tests that require setting up a connection.

  Such tests rely on `Phoenix.ConnTest` and also
  import other functionality to make it easier
  to build common data structures and query the data layer.

  Finally, if the test case interacts with the database,
  we enable the SQL sandbox, so changes done to the database
  are reverted at the end of every test. If you are using
  PostgreSQL, you can even run database tests asynchronously
  by setting `use CeilingUIWeb.ConnCase, async: true`, although
  this option is not recommended for other databases.
  """

  use ExUnit.CaseTemplate

  alias CeilingUI.Scenes.Storage, as: SceneStorage

  using do
    quote do
      # The default endpoint for testing
      @endpoint CeilingUIWeb.Endpoint

      use CeilingUIWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import CeilingUIWeb.ConnCase
    end
  end

  setup _tags do
    reset_scenes()
    SceneStorage.load_all()
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end

  defp reset_scenes do
    Application.get_env(:ceiling_ui, :scene_path)
    |> File.ls!()
    |> Enum.map(fn filename ->
      Path.join(Application.get_env(:ceiling_ui, :scene_path), filename)
    end)
    |> Enum.filter(fn path -> File.regular?(path) end)
    |> Enum.each(fn path -> File.rm!(path) end)

    basic_scene_filename = "basic_scene.toml"

    basic_scene_src_path =
      Path.join([Application.get_env(:ceiling_ui, :scene_path), "samples", basic_scene_filename])

    basic_scene_path =
      Path.join([Application.get_env(:ceiling_ui, :scene_path), basic_scene_filename])

    File.cp(basic_scene_src_path, basic_scene_path)
  end
end
