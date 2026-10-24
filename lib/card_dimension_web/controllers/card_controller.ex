defmodule CardDimensionWeb.CardController do
  use CardDimensionWeb, :controller

  alias CardDimension.{Cards, Trades}

  def index(conn, params) do
    player = conn.assigns.current_scope.player
    game = conn.assigns.game

    filter =
      Map.get(params, "filter", %{})
      |> Map.reject(fn {_field, value} -> value == "" end)

    cards =
      Cards.list(game, player.id, filter)

    IO.inspect(filter)

    conn
    |> render(:list,
      cards: cards,
      from_player: player,
      filter: filter
    )
  end

  def show(conn, %{"card_id" => card_id, "player" => player_id} = _params) do
    game = conn.assigns.game
    current_player = conn.assigns.current_scope.player
    model = CardDimension.Cards.list_player_copies(game, player_id, card_id)
    player = CardDimension.Accounts.get_player!(player_id)
    card_owned? = player.id == current_player.id

    trade =
      Trades.get_open_trade(game, from: current_player.id, to: player.id)
      |> List.first()

    # trades = game.get_open_trades(with: current_player)
    # IO.inspect(trades)
    render(conn, :show, model: model, player: player, trade: trade, card_owned?: card_owned?)
  end
end
