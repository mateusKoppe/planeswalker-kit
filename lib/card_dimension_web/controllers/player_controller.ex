defmodule CardDimensionWeb.PlayerController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    players = CardDimension.Accounts.list_players()

    conn
    |> render(:index, players: players)
  end

  def show(conn, %{"player" => player_id} = _params) do
    game_module = Module.concat(conn.assigns.game_module, Card)

    cards = game_module.get_collection(player_id)
    player = CardDimension.Accounts.get_player!(player_id)

    conn
    |> put_view(html: CardDimensionWeb.CardHTML)
    |> render(:list, cards: cards, from_player: player)
  end
end
