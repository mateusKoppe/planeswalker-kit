defmodule Card do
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
end
