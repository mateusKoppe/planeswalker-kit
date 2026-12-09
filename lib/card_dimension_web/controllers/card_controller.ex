defmodule CardDimensionWeb.CardController do
  use CardDimensionWeb, :controller

  alias CardDimension.{Cards}

  def index(conn, %{"player" => player_id} = params) do
    game = conn.assigns.game
    player = CardDimension.Accounts.get_player!(player_id)
    players = CardDimension.Accounts.list_players()

    action = Map.get(params, "action", %{})

    filter =
      Map.get(params, "filter", %{})
      |> Map.put("player_id", player.id)
      |> Map.reject(fn {_field, value} -> value == "" end)

    cards = CardDimension.Cards.list(game, filter)

    conn
    |> put_view(html: CardDimensionWeb.CardHTML)
    |> render(:list, cards: cards, from_player: player, filter: filter, action: action, players: players)
  end

  def index(conn, params) do
    game = conn.assigns.game
    players = CardDimension.Accounts.list_players()

    action = Map.get(params, "action", %{})

    filter =
      Map.get(params, "filter", %{})
      |> Map.reject(fn {_field, value} -> value == "" end)

    cards =
      Cards.list(game, filter)

    conn
    |> render(:list,
      cards: cards,
      from_player: nil,
      filter: filter,
      action: action,
      players: players
    )
  end

  def show(conn, %{"card" => card_id, "player" => player_id}) do
    game = conn.assigns.game
    current_player = conn.assigns.current_scope.player

    model = CardDimension.Cards.list_player_copies(game, player_id, card_id)
    player = CardDimension.Accounts.get_player!(player_id)
    card_owned? = player.id == current_player.id

    trade =
      CardDimension.Trades.get_open_trade(game, from: current_player.id, to: player.id)
      |> List.first()

    conn
    |> render(:show, model: model, player: player, trade: trade, card_owned?: card_owned?)
  end

  def show(conn, %{"card" => card_id}) do
    game = conn.assigns.game
    model = CardDimension.Cards.get_model!(game, card_id)

    players = CardDimension.Accounts.list_players()

    cards_by_player =
      model.player_cards
      |> Enum.group_by(& &1.player_id)
      |> Enum.map(fn {player_id, cards} ->
        {Enum.find(players, &(&1.id == player_id)), cards}
      end)

    render(conn, :show,
      model: model,
      cards_by_player: cards_by_player,
      players: players,
      player: nil,
      trade: nil,
      card_owned?: false
    )
  end

  def update_copy(conn, %{"card_id" => card_id, "copy_id" => copy_id, "card" => attrs} = params) do
    game = conn.assigns.game
    card = Cards.get!(game, copy_id)

    ## TODO: Add some case here and some feedback, some flash, idk
    Cards.update_card_copy(game, card, attrs)

    redirect_to = Map.get(params, "redirect_to", "/#{game.code()}/cards/#{card_id}")

    conn |> redirect(to: redirect_to)
  end
end
