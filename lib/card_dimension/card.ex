defmodule CardDimension.Card do
  alias CardDimension.{Scryfall}
  def get_image(card) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    filename = cached_file_name(card)
    image_path = Path.join([cache_dir, String.downcase(card["set"]), "images", filename])

    case File.read(image_path) do
      {:ok, image} -> image
      {:error, _} -> download_card_image(card)
    end
  end

  def download_card_image(card) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    image_path = Path.join([cache_dir, String.downcase(card["set"]), "images"])
    File.mkdir_p(image_path)

    filename = cached_file_name(card)
    image_blob = Scryfall.get_image(card["image_uri"])
    File.write!(Path.join([image_path, filename]), image_blob)

    image_blob
  end

  def cached_file_name(%{"name" => name, "set" => set, "collector_number" => number}) do
    card_file_name = String.replace(name, "//", "_,,_")
    "#{String.upcase(set)}-#{String.pad_leading(number, 3, "0")} - #{card_file_name}.png"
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
