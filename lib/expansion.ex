defmodule Expansion do
  def expansion_config("mrd"), do: pack_config_classic_draft()
  def expansion_config("dst"), do: pack_config_classic_draft()
  def expansion_config("5dn"), do: pack_config_classic_draft()
  def expansion_config("chk"), do: pack_config_classic_draft()
  def expansion_config("bok"), do: pack_config_classic_draft()
  def expansion_config("sok"), do: pack_config_classic_draft()
  def expansion_config("rav"), do: pack_config_classic_draft()
  def expansion_config("gpt"), do: pack_config_classic_draft()
  def expansion_config("dis"), do: pack_config_classic_draft()
  def expansion_config(_other), do: raise "Invalid SET"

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
        [filter: [config_filter_rarity("rare")], amount: 1],
        [filter: [config_filter_rarity("uncommon")], amount: 3],
        [filter: [config_filter_rarity("common"), config_remove_basic_land()], amount: 11]
      ],
      validate: [
        &color_balance/1
      ]
    }
  end

  def config_remove_basic_land(), do: &(not String.contains?(&1["type_line"], "Basic Land"))
  def config_filter_rarity(rarity), do: &(&1["rarity"] == rarity)

  def get_expansion(set) do
    cards =
      Scryfall.get_cards(%{"set" => set, "-type" => "'Basic Land'", "order" => "set"})
      |> Enum.map(&Card.format_cards/1)
    config = expansion_config(set)

    { config, cards }
  end
end
