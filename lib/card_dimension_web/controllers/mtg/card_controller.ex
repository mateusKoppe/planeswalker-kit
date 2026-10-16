defmodule CardDimensionWeb.Mtg.CardController do
  alias CardDimension.Mtg
  use CardDimensionWeb, :controller

  def index(conn, params) do
    IO.inspect(params)
    IO.inspect(conn)
    player = conn.assigns.current_scope.player

    cards =
      Mtg.list_cards(player.id)

    conn
    |> render(:list,
      cards: cards
    )
  end
end
