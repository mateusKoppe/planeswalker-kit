defmodule CardDimensionWeb.PageController do
  use CardDimensionWeb, :controller

  def home(conn, _params) do
    redirect(conn, to: "/login")
  end
end
