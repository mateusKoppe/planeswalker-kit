defmodule CardDimension.Mtg.Pack do
  alias CardDimension.Mtg.{Product, Pack}

  def open_packs(key, amount \\ 1) do
    config = Product.expansion_config(key)
    expansion_cards = CardDimension.Cards.from_product(CardDimension.GameMtg, key)

    Enum.map(1..amount, fn _ -> open_pack(config, expansion_cards) end)
  end

  ## Not the best approach but will work for now
  def open_seeded_pack(set, seed) do
    config = Product.expansion_config(set)
    cards = CardDimension.Cards.from_product(CardDimension.GameMtg, set)
    old_seed = :rand.export_seed()
    :rand.seed(:exs1024, seed)

    pack = open_pack(config, cards)

    if old_seed != :undefined do
      ## TODO: Fix this
      :rand.seed(old_seed)
    end

    pack
  end

  def open_pack(config, cards) do
    pack =
      Enum.reduce(config[:get], [], fn sheet, acc ->
        [filter: filters, amount: amount] = sheet
        combined_filter = fn card -> Enum.all?(filters, & &1.(card)) end

        sheet_cards =
          Enum.filter(cards, combined_filter)

        acc ++ Enum.take_random(sheet_cards, amount)
      end)

    validated = Enum.all?(config[:validate], & &1.(pack))

    if validated do
      pack
    else
      Pack.open_pack(config, cards)
    end
  end
end
