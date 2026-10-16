defmodule CardDimensionWeb.Components.CardComponents do
  def card_image_src(%CardDimension.Mtg.CardModel{set_code: set_code}) do
    "/images/cache/mtg/#{set_code}.png"
  end

  def card_image_src(%CardDimension.Ygo.CardModel{ygo_id: ygo_id}) do
    "/images/cache/ygo/#{ygo_id}.jpg"
  end
end
