defmodule CardDimension.Pack do
  alias CardDimension.{Expansion, Pack}
  def open_packs(key, amount \\ 1) do
    {config, expansion_cards} = Expansion.get_expansion(key)

    Enum.map(1..amount, fn _ -> open_pack(config, expansion_cards) end)
  end

  ## Not the best approach but will work nicely for now
  def open_seeded_pack(set, seed) do
    {config, cards} = Expansion.get_expansion(set)
    old_seed = :rand.export_seed()
    :rand.seed(:exs1024, seed)

    pack = open_pack(config, cards)
    IO.inspect(pack)

    if old_seed != :undefined do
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
