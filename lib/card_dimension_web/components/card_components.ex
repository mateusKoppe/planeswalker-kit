defmodule CardDimensionWeb.Components.CardComponents do
  def card_image_src(%CardDimension.Mtg.CardModel{id: id}) do
    "/images/cache/mtg/#{id}.png"
  end

  def card_image_src(%CardDimension.Ygo.CardModel{ygo_id: ygo_id}) do
    "/images/cache/ygo/#{ygo_id}.jpg"
  end
end
