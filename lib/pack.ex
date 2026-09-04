defmodule Pack do
  def open_pack(expansion_key) do
    expansion = Expansion.get_expansion(expansion_key)
    filter_expansion =
      Enum.filter(expansion, &(not String.contains?(&1["type_line"], "Basic Land")))

    rarity_cards = Enum.group_by(filter_expansion, & &1["rarity"])

    target_colors = ["W", "U", "B", "R", "G"]
    commons_color = Enum.group_by(rarity_cards["common"], & &1["colors"])

    color_balanced =
      Enum.map(target_colors, fn color ->
        Enum.random(commons_color[[color]])
      end)

    color_balanced ++
      Enum.take_random(rarity_cards["common"] -- color_balanced, 6) ++
      Enum.take_random(rarity_cards["uncommon"], 3) ++
      Enum.take_random(rarity_cards["uncommon"], 1)
  end
end
