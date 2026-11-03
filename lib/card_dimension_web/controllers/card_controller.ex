defmodule CardDimensionWeb.CardController do
  use CardDimensionWeb, :controller

  alias CardDimension.{Cards}

  def index(conn, params) do
    game = conn.assigns.game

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
      action: action
    )
  end

  def show(conn, %{"card" => card_id}) do
    game = conn.assigns.game
    model = CardDimension.Cards.get_model!(game, card_id)

    players = CardDimension.Accounts.list_players()

    cards_by_player =
      model.cards
      |> Enum.group_by(& &1.player_id)
      |> Enum.map(fn {player_id, cards} -> 
        {Enum.find(players, & &1.id == player_id), cards}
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
end
