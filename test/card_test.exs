defmodule CardTest do
  use ExUnit.Case
  doctest Card

  test "format_cards" do
    raw_card = %{
      "name" => "Test",
      "set" => "tst",
      "rarity" => "common",
      "colors" => ["U"],
      "type_line" => "Land",
      "collector_number" => "123",
      "image_uris" => %{
        "png" => "image.png"
      },
      "extra_info_not_to_add" => "ignore this"
    }
    assert Card.format_cards(raw_card) == %{
      "name" => "Test",
      "set" => "tst",
      "rarity" => "common",
      "colors" => ["U"],
      "type_line" => "Land",
      "collector_number" => "123",
      "image_uri" => "image.png"
    }

  end
end
