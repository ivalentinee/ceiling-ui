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

    get "/", PageController, :home
  end

  scope "/api", CeilingUIWeb.API do
    pipe_through :api

    get "/zones", ZoneController, :index
    post "/zones/run", ZoneController, :run
    post "/zones/stop", ZoneController, :stop

    get "/scenes", SceneController, :index
    get "/scenes/:name", SceneController, :get
    post "/scenes", SceneController, :add
    delete "/scenes/:name", SceneController, :remove
  end

  if Application.compile_env(:ceiling_ui, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: CeilingUIWeb.Telemetry
    end
  end
end
