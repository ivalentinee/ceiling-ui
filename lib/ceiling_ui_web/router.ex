defmodule CeilingUIWeb.Router do
  use CeilingUIWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :put_root_layout, html: {CeilingUIWeb.Layouts, :root}
  end

  pipeline :api do
    plug :put_format, "json"
    plug :accepts, ["json"]
  end

  scope "/", CeilingUIWeb do
    pipe_through :browser
    live "/", CeilingLive
    live "/editor", EditorLive
    live "/preview", PreviewLive
  end

  scope "/api", CeilingUIWeb.API do
    pipe_through :api
    get "/scenes", SceneController, :index
    post "/scenes/run", SceneController, :run
    post "/scenes/stop", SceneController, :stop
    post "/scenes/reload", SceneController, :reload
  end
end
