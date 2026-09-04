defmodule Cli do
  def main(args) do
    case args do
      ["open-booster", expansion, folder] -> open_booster(expansion, folder)
    end
  end

  def open_booster(expansion, folder) do
    pack = Pack.open_pack(expansion)
    Collection.save_cards(pack, folder)
  end
end
