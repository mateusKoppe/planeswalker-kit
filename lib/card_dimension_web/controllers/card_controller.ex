defmodule CardDimensionWeb.CardController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    player = conn.assigns.current_scope.player
    game_module = conn.assigns.game_module

    cards =
      game_module.list_cards(player.id)

    conn
    |> render(:list,
      cards: cards,
      from_player: player
    )
  end
end
