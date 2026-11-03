defmodule CardDimensionWeb.DeckControllerTest do
  use CardDimensionWeb.ConnCase

  import CardDimension.DecksFixtures

  @create_attrs %{name: "some name", description: "some description"}
  @update_attrs %{name: "some updated name", description: "some updated description"}
  @invalid_attrs %{name: nil, description: nil}

  describe "index" do
    test "lists all decks", %{conn: conn} do
      conn = get(conn, ~p"/decks")
      assert html_response(conn, 200) =~ "Listing Decks"
    end
  end

  describe "new deck" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/decks/new")
      assert html_response(conn, 200) =~ "New Deck"
    end
  end

  describe "create deck" do
    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/decks", deck: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/decks/#{id}"

      conn = get(conn, ~p"/decks/#{id}")
      assert html_response(conn, 200) =~ "Deck #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/decks", deck: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Deck"
    end
  end

  describe "edit deck" do
    setup [:create_deck]

    test "renders form for editing chosen deck", %{conn: conn, deck: deck} do
      conn = get(conn, ~p"/decks/#{deck}/edit")
      assert html_response(conn, 200) =~ "Edit Deck"
    end
  end

  describe "update deck" do
    setup [:create_deck]

    test "redirects when data is valid", %{conn: conn, deck: deck} do
      conn = put(conn, ~p"/decks/#{deck}", deck: @update_attrs)
      assert redirected_to(conn) == ~p"/decks/#{deck}"

      conn = get(conn, ~p"/decks/#{deck}")
      assert html_response(conn, 200) =~ "some updated name"
    end

    test "renders errors when data is invalid", %{conn: conn, deck: deck} do
      conn = put(conn, ~p"/decks/#{deck}", deck: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Deck"
    end
  end

  describe "delete deck" do
    setup [:create_deck]

    test "deletes chosen deck", %{conn: conn, deck: deck} do
      conn = delete(conn, ~p"/decks/#{deck}")
      assert redirected_to(conn) == ~p"/decks"

      assert_error_sent 404, fn ->
        get(conn, ~p"/decks/#{deck}")
      end
    end
  end

  defp create_deck(_) do
    deck = deck_fixture()

    %{deck: deck}
  end
end
