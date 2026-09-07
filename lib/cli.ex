defmodule Cli do
  def main(args) do
    case args do
      ["open-booster", expansion, folder] -> open_booster(expansion, folder)
      ["card-list", folder] -> get_card_list(folder)
      ["save-card-list", card_list] -> Collection.save_card_list(card_list)
    end
  end

  def open_booster(expansion, folder) do
    [pack] = Pack.open_packs(expansion, 1)
    Collection.save_cards(pack, folder)
  end

  def get_card_list(folder) do
    output = Collection.get_card_list(folder)
    IO.puts(output)
  end
end
