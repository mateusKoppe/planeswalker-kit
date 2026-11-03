defmodule CardDimension.DecksTest do
  use CardDimension.DataCase

  alias CardDimension.Decks

  describe "decks" do
    alias CardDimension.Decks.Deck

    import CardDimension.AccountsFixtures, only: [player_scope_fixture: 0]
    import CardDimension.DecksFixtures

    @invalid_attrs %{name: nil, description: nil}

    test "list_decks/1 returns all scoped decks" do
      scope = player_scope_fixture()
      other_scope = player_scope_fixture()
      deck = deck_fixture(scope)
      other_deck = deck_fixture(other_scope)
      assert Decks.list_decks(scope) == [deck]
      assert Decks.list_decks(other_scope) == [other_deck]
    end

    test "get_deck!/2 returns the deck with given id" do
      scope = player_scope_fixture()
      deck = deck_fixture(scope)
      other_scope = player_scope_fixture()
      assert Decks.get_deck!(scope, deck.id) == deck
      assert_raise Ecto.NoResultsError, fn -> Decks.get_deck!(other_scope, deck.id) end
    end

    test "create_deck/2 with valid data creates a deck" do
      valid_attrs = %{name: "some name", description: "some description"}
      scope = player_scope_fixture()

      assert {:ok, %Deck{} = deck} = Decks.create_deck(scope, valid_attrs)
      assert deck.name == "some name"
      assert deck.description == "some description"
      assert deck.player_id == scope.player.id
    end

    test "create_deck/2 with invalid data returns error changeset" do
      scope = player_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Decks.create_deck(scope, @invalid_attrs)
    end

    test "update_deck/3 with valid data updates the deck" do
      scope = player_scope_fixture()
      deck = deck_fixture(scope)
      update_attrs = %{name: "some updated name", description: "some updated description"}

      assert {:ok, %Deck{} = deck} = Decks.update_deck(scope, deck, update_attrs)
      assert deck.name == "some updated name"
      assert deck.description == "some updated description"
    end

    test "update_deck/3 with invalid scope raises" do
      scope = player_scope_fixture()
      other_scope = player_scope_fixture()
      deck = deck_fixture(scope)

      assert_raise MatchError, fn ->
        Decks.update_deck(other_scope, deck, %{})
      end
    end

    test "update_deck/3 with invalid data returns error changeset" do
      scope = player_scope_fixture()
      deck = deck_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Decks.update_deck(scope, deck, @invalid_attrs)
      assert deck == Decks.get_deck!(scope, deck.id)
    end

    test "delete_deck/2 deletes the deck" do
      scope = player_scope_fixture()
      deck = deck_fixture(scope)
      assert {:ok, %Deck{}} = Decks.delete_deck(scope, deck)
      assert_raise Ecto.NoResultsError, fn -> Decks.get_deck!(scope, deck.id) end
    end

    test "delete_deck/2 with invalid scope raises" do
      scope = player_scope_fixture()
      other_scope = player_scope_fixture()
      deck = deck_fixture(scope)
      assert_raise MatchError, fn -> Decks.delete_deck(other_scope, deck) end
    end

    test "change_deck/2 returns a deck changeset" do
      scope = player_scope_fixture()
      deck = deck_fixture(scope)
      assert %Ecto.Changeset{} = Decks.change_deck(scope, deck)
    end
  end

  describe "decks" do
    alias CardDimension.Decks.Deck

    import CardDimension.DecksFixtures

    @invalid_attrs %{name: nil, description: nil}

    test "list_decks/0 returns all decks" do
      deck = deck_fixture()
      assert Decks.list_decks() == [deck]
    end

    test "get_deck!/1 returns the deck with given id" do
      deck = deck_fixture()
      assert Decks.get_deck!(deck.id) == deck
    end

    test "create_deck/1 with valid data creates a deck" do
      valid_attrs = %{name: "some name", description: "some description"}

      assert {:ok, %Deck{} = deck} = Decks.create_deck(valid_attrs)
      assert deck.name == "some name"
      assert deck.description == "some description"
    end

    test "create_deck/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Decks.create_deck(@invalid_attrs)
    end

    test "update_deck/2 with valid data updates the deck" do
      deck = deck_fixture()
      update_attrs = %{name: "some updated name", description: "some updated description"}

      assert {:ok, %Deck{} = deck} = Decks.update_deck(deck, update_attrs)
      assert deck.name == "some updated name"
      assert deck.description == "some updated description"
    end

    test "update_deck/2 with invalid data returns error changeset" do
      deck = deck_fixture()
      assert {:error, %Ecto.Changeset{}} = Decks.update_deck(deck, @invalid_attrs)
      assert deck == Decks.get_deck!(deck.id)
    end

    test "delete_deck/1 deletes the deck" do
      deck = deck_fixture()
      assert {:ok, %Deck{}} = Decks.delete_deck(deck)
      assert_raise Ecto.NoResultsError, fn -> Decks.get_deck!(deck.id) end
    end

    test "change_deck/1 returns a deck changeset" do
      deck = deck_fixture()
      assert %Ecto.Changeset{} = Decks.change_deck(deck)
    end
  end
end
