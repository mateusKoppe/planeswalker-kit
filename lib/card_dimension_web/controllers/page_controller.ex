defmodule CardDimensionWeb.PageController do
  use CardDimensionWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
