defmodule Expansion do
  def get_expansion(set) do
    Scryfall.get_cards(%{"set" => set, "-type" => "'Basic Land'", "order" => "set"})
      |> Enum.map(&Card.format_cards/1)
  end
end
