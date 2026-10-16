defmodule CardDimensionWeb.PageController do
  use CardDimensionWeb, :controller

  def home(conn, _params) do
    redirect(conn, to: "/players/log-in")
  end
end
