defmodule CardDimensionWeb.Ygo.CardController do
  alias CardDimension.Ygo.{CardModel, Card}
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    # user = conn.assigns.player
    player = conn.assigns.current_scope.player
    cards = Card.get_collection(player.id)

    conn
    |> render(:list,
      cards: cards,
      layout: {CardDimensionWeb.Layouts, "ygo"}
    )
  end
end
