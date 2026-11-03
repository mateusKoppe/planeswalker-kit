defmodule CardDimensionWeb.DeckController do
  use CardDimensionWeb, :controller

  alias CardDimension.Decks
  # alias CardDimension.Decks.Deck

  def index(conn, _params) do
    decks = Decks.list_decks(conn.assigns.game)
    render(conn, :index, decks: decks)
  end

  def new(conn, _params) do
    game = conn.assigns.game
    deck_schema = game.deck_schema
    changeset = Decks.change_deck(conn.assigns.game, struct(deck_schema))
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"deck" => deck_params}) do
    game = conn.assigns.game
    player = conn.assigns.current_scope.player
    deck_params = Map.put(deck_params, "player_id", player.id)

    case Decks.create_deck(game, deck_params) do
      {:ok, deck} ->
        conn
        |> put_flash(:info, "Deck created successfully.")
        |> redirect(to: ~p"/#{game.code}/decks/#{deck}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  #
  def show(conn, %{"id" => id}) do
    deck = Decks.get_deck!(conn.assigns.game, id)
    render(conn, :show, deck: deck)
  end

  def edit(conn, %{"id" => id}) do
    deck = Decks.get_deck!(conn.assigns.game, id)
    changeset = Decks.change_deck(conn.assigns.game, deck)
    render(conn, :edit, deck: deck, changeset: changeset)
  end

  def update(conn, %{"id" => id, "deck" => deck_params}) do
    game = conn.assigns.game
    deck = Decks.get_deck!(conn.assigns.game, id)

    case Decks.update_deck(game, deck, deck_params) do
      {:ok, deck} ->
        conn
        |> put_flash(:info, "Deck updated successfully.")
        |> redirect(to: ~p"/#{game.code}/decks/#{deck}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, deck: deck, changeset: changeset)
    end
  end

  def update_cards(conn, %{"deck" => deck_id, "cards" => cards}) do
    game = conn.assigns.game
    deck = Decks.get_deck!(game, deck_id)

    cards =
      Enum.map(cards, fn {card_id, _} ->
        struct(game.card_model_schema, %{id: card_id})
      end)

    Decks.add_cards(game, deck, cards) 

    conn 
    |> redirect(to: ~p"/#{game.code}/decks/#{deck.id}")

  end

  def delete(conn, %{"id" => id}) do
    game = conn.assigns.game
    deck = Decks.get_deck!(game, id)
    {:ok, _deck} = Decks.delete_deck(deck)

    conn
    |> put_flash(:info, "Deck deleted successfully.")
    |> redirect(to: ~p"/#{game.code}/decks")
  end
end
