defmodule CardDimensionWeb.GameController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    render(conn, :index)
  end
end
