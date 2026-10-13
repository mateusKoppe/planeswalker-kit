defmodule CardDimensionWeb.Ygo.YgoCollectionController do
  alias CardDimension.Ygo.{YgoCard, YgoCollection}
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    cards = YgoCollection.get_collection(1)

    conn
    |> render(:list,
      cards: cards,
      layout: {CardDimensionWeb.Layouts, "ygo"}
    )
  end
end
