defmodule CardDimensionWeb.Mtg.CardController do
  alias CardDimension.Mtg
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    # player = conn.assigns.current_scope.player
    cards = Mtg.list_cards()
      |> Enum.map(& &1.card_model)

    # conn |> json(%{cards: Enum.map(cards, & &1.card_model.name)})

    conn
    |> render(:list,
      cards: cards
    )
  end
end
