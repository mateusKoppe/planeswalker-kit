defmodule CardDimension.DecksTest do
  use ExUnit.Case
  import CardDimension.Decks

  test "Format YGO import" do
    deck = %CardDimension.Ygo.Deck{id: 1, player_id: 1}

    import_text = """
    #main
    111
    111
    222

    #extra
    333
    444

    !side
    444
    555
    """

    expected_import = %{
      main: [{111, 2}, {222, 1}],
      extra: [{333, 1}, {444, 1}],
      side: [{444, 1}, {555, 1}]
    }

    assert format_import_text(deck, import_text) == expected_import
  end

  test "Format Mtg import" do
    deck = %CardDimension.Mtg.Deck{id: 1, player_id: 1}

    ## Should support with and without set code
    import_text = """
    Mainboard
    1x Parallectric Feedback (gpt)
    2x Remand

    Sideboard
    1x Blockbuster (rav)
    2x Dream Leash
    """

    ## Set will be ignored for now
    expected_import = %{
      main: [{"Parallectric Feedback", 1}, {"Remand", 2}],
      side: [{"Blockbuster", 1}, {"Dream Leash", 2}]
    }

    assert format_import_text(deck, import_text) == expected_import
  end
end
