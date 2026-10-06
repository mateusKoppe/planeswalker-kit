defmodule CardDimension.Expansion do
  alias CardDimension.{Card, Collection, Scryfall}

  def expansion_config("mrd"), do: pack_config_classic_draft()
  def expansion_config("dst"), do: pack_config_classic_draft()
  def expansion_config("5dn"), do: pack_config_classic_draft()
  def expansion_config("chk"), do: pack_config_classic_draft()
  def expansion_config("bok"), do: pack_config_classic_draft()
  def expansion_config("sok"), do: pack_config_classic_draft()
  def expansion_config("rav"), do: pack_config_classic_draft()
  def expansion_config("gpt"), do: pack_config_classic_draft()
  def expansion_config("dis"), do: pack_config_classic_draft()
  def expansion_config(_other), do: raise("Invalid SET")

  def color_balance(pack) do
    target_colors = ["W", "U", "B", "R", "G"]

    validate_color = fn color ->
      Enum.any?(pack, fn card -> color in card["colors"] end)
    end

    Enum.all?(target_colors, validate_color)
  end

  def pack_config_classic_draft do
    %{
      get: [
        [filter: [config_filter_rarity("common"), config_remove_basic_land()], amount: 11],
        [filter: [config_filter_rarity("uncommon")], amount: 3],
        [filter: [config_filter_rarity("rare")], amount: 1]
      ],
      validate: [
        &color_balance/1
      ]
    }
  end

  def config_remove_basic_land(), do: &(not String.contains?(&1["type_line"], "Basic Land"))
  def config_filter_rarity(rarity), do: &(&1["rarity"] == rarity)

  def get_expansion(set) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    cache_set_file = "#{cache_dir}/#{set}/set_cards.json"

    cards =
      File.read!(cache_set_file) |> JSON.decode!()

    config = expansion_config(set)

    {config, cards}
  end

  def download_expansion(set) do
    cards =
      Scryfall.get_cards(%{"set" => set, "order" => "set", "unique" => "art"})
      |> Enum.map(&Card.format_cards/1)

    cache_cards(set, cards)
    download_expansion_images(set, cards)
  end

  def download_expansion_images(set, cards) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    cache_set_images = Path.join([cache_dir, set, "images"])
    Collection.save_cards(cards, cache_set_images, with_id: false)
  end

  def cache_cards(set, cards) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    set_folder = Path.join([cache_dir, set])
    File.mkdir_p(set_folder)

    cache_set_file = "#{set_folder}/set_cards.json"

    json = JSON.encode!(cards)
    File.write!(cache_set_file, json)
  end
end
