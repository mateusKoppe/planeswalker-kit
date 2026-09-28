defmodule Card do
  def get_image(card) do
    cache_dir = Application.get_env(:planeswalkerkit, Planeswalkerkit)[:cache_folder]
    filename = cached_file_name(card)
    image_path = Path.join([cache_dir, String.downcase(card["set"]), "images", filename])
    File.read!(image_path)
  end

  def cached_file_name(%{"name" => name, "set" => set, "collector_number" => number}) do
    "#{String.upcase(set)}-#{String.pad_leading(number, 3, "0")} - #{name}.png"
  end

  def format_cards(raw_card) do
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
