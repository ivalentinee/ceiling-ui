defmodule CeilingUIWeb.PageController do
  use CeilingUIWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
