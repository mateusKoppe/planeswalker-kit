defmodule Cli do
  def main(args) do
    case args do
      ["open-booster", expansion, folder] ->
        open_booster(expansion, 1, folder)

      ["open-booster", expansion, amount, folder] ->
        open_booster(expansion, String.to_integer(amount), folder)

      ["card-list", folder] ->
        get_card_list(folder)

      ["print-cards", folder] ->
        get_card_list(folder, only_printed: true)

      ["save-card-list", card_list] ->
        Collection.save_card_list(card_list)
    end
  end

  def open_booster(expansion, amount, folder) do
    packs = Pack.open_packs(expansion, amount)

    packs
    |> Enum.with_index(1)
    |> Enum.each(fn {pack, index} ->
      Collection.save_cards(pack, "#{folder}/#{expansion}/booster-#{index}")
    end)
  end

  def get_card_list(folder, options \\ []) do
    output = Collection.get_card_list(folder, options)
    IO.puts(output)
  end
end
