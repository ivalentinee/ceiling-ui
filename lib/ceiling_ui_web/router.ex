defmodule CeilingUIWeb.Router do
  use CeilingUIWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CeilingUIWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :put_format, "json"
    plug :accepts, ["json"]
  end

  scope "/", CeilingUIWeb do
    pipe_through :browser
  end

  scope "/api", CeilingUIWeb.API do
    pipe_through :api
    get "/scenes", SceneController, :index
    post "/scenes/run", SceneController, :run
    post "/scenes/stop", SceneController, :stop
    post "/scenes/reload", SceneController, :reload
  end
end
