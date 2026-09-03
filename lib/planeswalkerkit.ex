defmodule Planeswalkerkit do
  @moduledoc """
  Documentation for `Planeswalkerkit`.
  """

  def formatCards(raw_card) do
    %{
      "name" => raw_card["name"],
      "set" => raw_card["set"],
      "rarity" => raw_card["rarity"],
      "colors" => raw_card["colors"],
      "type_line" => raw_card["type_line"],
      "collector_number" => raw_card["collector_number"],
      "image_uri" => raw_card["image_uris"]["png"]
    }
  end

  def get_collection(set) do
    get_collection(set, 1)
  end

  def get_collection(set, page) do
    query = URI.encode_query(%{"q" => "set:#{set} -type:'Basic Land' order:set", "page" => page})

    response =
      Req.get!(
        "https://api.scryfall.com/cards/search?" <> query,
        headers: [
          {"accept", "*/*"},
          {"User-Agent", "MTGExampleApp/1.0"}
        ]
      )

    cards = Enum.map(response.body["data"], &Planeswalkerkit.formatCards/1)

    next_page =
      if response.body["has_more"] do
        get_collection(set, page + 1)
      else
        []
      end

    cards ++ next_page
  end

  def open_booster(collection) do
    filter_collection =
      Enum.filter(collection, &(not String.contains?(&1["type_line"], "Basic Land")))

    rarity_cards = Enum.group_by(filter_collection, & &1["rarity"])

    target_colors = ["W", "U", "B", "R", "G"]
    commons_color = Enum.group_by(rarity_cards["common"], & &1["colors"])

    color_balanced =
      Enum.map(target_colors, fn color ->
        Enum.random(commons_color[[color]])
      end)

    color_balanced ++
      Enum.take_random(rarity_cards["common"] -- color_balanced, 6) ++
      Enum.take_random(rarity_cards["uncommon"], 3) ++
      Enum.take_random(rarity_cards["uncommon"], 1)
  end

  def main(_args) do
    collection = get_collection("rav")
    IO.inspect(open_booster(collection))
  end
end
