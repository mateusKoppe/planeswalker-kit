defmodule CardDimensionWeb.PlayerController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    players = CardDimension.Accounts.list_players()

    conn
    |> render(:index, players: players)
  end

  def show(conn, %{"player" => player_id} = params) do
    game = conn.assigns.game
    player = CardDimension.Accounts.get_player!(player_id)

    action = Map.get(params, "action", %{})

    filter =
      Map.get(params, "filter", %{})
      |> Map.put("player_id", player.id)
      |> Map.reject(fn {_field, value} -> value == "" end)

    cards = CardDimension.Cards.list(game, filter)

    conn
    |> put_view(html: CardDimensionWeb.CardHTML)
    |> render(:list, cards: cards, from_player: player, filter: filter, action: action)
  end

  def show_card(conn, %{"card" => card_id, "player" => player_id} = _params) do
    game = conn.assigns.game
    current_player = conn.assigns.current_scope.player
    model = CardDimension.Cards.list_player_copies(game, player_id, card_id)
    player = CardDimension.Accounts.get_player!(player_id)
    card_owned? = player.id == current_player.id

    trade =
      CardDimension.Trades.get_open_trade(game, from: current_player.id, to: player.id)
      |> List.first()

    conn
    |> put_view(html: CardDimensionWeb.CardHTML)
    |> render(:show, model: model, player: player, trade: trade, card_owned?: card_owned?)
  end
end
