defmodule CardDimensionWeb.PlayerController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    players = CardDimension.Accounts.list_players()

    conn
    |> render(:index, players: players)
  end
end
