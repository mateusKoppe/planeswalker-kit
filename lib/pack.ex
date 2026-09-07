defmodule Pack do
  def expansion_config("rav"), do: rav_like_config()
  def expansion_config("gpt"), do: rav_like_config()
  def expansion_config("dis"), do: rav_like_config()
  def expansion_config(_other), do: nil

  # 2. Keep the configuration structure isolated in its own private function
  def rav_like_config do
    %{
      get: [
        [rarity: "rare", amount: 1],
        [rarity: "uncommon", amount: 3],
        [rarity: "common", amount: 11]
      ],
      validate: [
        &color_balance/1
      ]
    }
  end

  def color_balance(pack) do
    target_colors = ["W", "U", "B", "R", "G"]

    validate_color = fn color ->
      Enum.any?(pack, fn card -> color in card["colors"] end)
    end

    Enum.all?(target_colors, validate_color)
  end

  def open_packs(key, amount) do
    expansion_cards = Expansion.get_expansion(key)

    Enum.map(1..amount, fn _ -> open_pack(key, expansion_cards) end)
  end

  def open_pack(key, cards) do
    config = expansion_config(key)

    pack =
      Enum.reduce(config[:get], [], fn sheet, acc ->
        [rarity: rarity, amount: amount] = sheet
        sheet_cards = Enum.filter(cards, fn card -> card["rarity"] == rarity end)
        acc ++ Enum.take_random(sheet_cards, amount)
      end)

    validated = Enum.all?(config[:validate], & &1.(pack))

    if validated do
      pack
    else
      Pack.open_pack(key, cards)
    end
  end
end
