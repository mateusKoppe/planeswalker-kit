defmodule CardDimensionWeb.CardController do
  use CardDimensionWeb, :controller

  alias CardDimension.{Cards, Trades}

  def index(conn, _params) do
    player = conn.assigns.current_scope.player
    game_module = conn.assigns.game_module

    cards =
      Cards.list(game_module, player.id)

    conn
    |> render(:list,
      cards: cards,
      from_player: player
    )
  end

  def show(conn, %{"card_id" => card_id, "player" => player_id} = _params) do
    game_module = conn.assigns.game_module
    current_player = conn.assigns.current_scope.player
    model = CardDimension.Cards.list_player_copies(game_module, player_id, card_id)
    player = CardDimension.Accounts.get_player!(player_id)
    card_owned? = player.id == current_player.id

    trade =
      Trades.get_open_trade(game_module, from: current_player.id, to: player.id)
      |> List.first()

    # trades = game_module.get_open_trades(with: current_player)
    # IO.inspect(trades)
    render(conn, :show, model: model, player: player, trade: trade, card_owned?: card_owned?)
  end
end
