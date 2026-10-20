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

  def show(conn, %{"card_id" => card_id, "player" => player_id} = _params) do
    game_module = conn.assigns.game_module
    current_player = conn.assigns.current_scope.player
    card = game_module.list_player_card_copies(player_id, card_id)
    player = CardDimension.Accounts.get_player!(player_id)
    trade = game_module.get_open_trade(from: current_player.id, to: player.id) |> List.first()
    render(conn, :show, card: card, player: player, trade: trade)
  end
end
