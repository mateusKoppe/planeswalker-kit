defmodule CardDimensionWeb.DeckController do
  use CardDimensionWeb, :controller

  alias CardDimension.Decks
  alias CardDimension.Repo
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
        # |> put_flash(:info, "Deck created successfully.")
        |> redirect(to: "/#{game.code()}/decks/#{deck.id}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    deck = Decks.get_deck!(conn.assigns.game, id)

    deck_types =
      Decks.get_deck_types(conn.assigns.game, id)
      |> Enum.group_by(& &1.type)

    render(conn, :show, deck_types: deck_types, deck: deck)
  end

  def edit(conn, %{"id" => id}) do
    deck = Decks.get_deck!(conn.assigns.game, id)
    changeset = Decks.change_deck(conn.assigns.game, deck)

    deck_types =
      Decks.get_deck_types(conn.assigns.game, id)
      |> Enum.group_by(& &1.type)

    render(conn, :edit, deck: deck, deck_types: deck_types, changeset: changeset)
  end

  def update(conn, %{"id" => id, "deck" => deck_params}) do
    game = conn.assigns.game
    deck = Decks.get_deck!(conn.assigns.game, id)

    case Decks.update_deck(game, deck, deck_params) do
      {:ok, deck} ->
        conn
        |> put_flash(:info, "Deck updated successfully.")
        |> redirect(to: "/#{game.code()}/decks/#{deck.id}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, deck: deck, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    game = conn.assigns.game
    deck = Decks.get_deck!(game, id)
    {:ok, _deck} = Decks.delete_deck(deck)

    conn
    |> put_flash(:info, "Deck deleted successfully.")
    |> redirect(to: "/#{game.code()}/decks")
  end

  def add_cards(conn, %{"deck" => deck_id, "cards" => cards}) do
    game = conn.assigns.game
    deck = Decks.get_deck!(game, deck_id)

    cards =
      Enum.map(cards, fn {card_id, _} ->
        struct(game.card_model_schema(), %{id: card_id})
      end)

    Decks.add_cards(game, deck, cards)

    conn
    |> redirect(to: "/#{game.code()}/decks/#{deck.id}")
  end

  def update_cards(conn, %{"deck" => deck_id, "cards" => cards}) do
    game = conn.assigns.game
    deck_card_schema = game.deck_card_schema()

    Enum.map(cards, fn {id, attrs} ->
      Decks.get_deck_card!(game, deck_id, id)
      |> deck_card_schema.changeset(attrs)
      |> Repo.update()
    end)

    conn
    |> redirect(to: "/#{game.code()}/decks/#{deck_id}/edit")
  end

  def delete_card(conn, %{"deck" => deck_id, "card" => card_id}) do
    game = conn.assigns.game

    deck_card = Decks.get_deck_card!(game, deck_id, card_id)

    {:ok, _deck} = Decks.delete_card(deck_card)

    conn
    |> redirect(to: "/#{game.code()}/decks/#{deck_id}/edit")
  end

  def import_cards(conn, %{"card_list" => card_list, "deck" => deck_id} = params) do
    game = conn.assigns.game
    player = conn.assigns.current_scope.player
    deck = Decks.get_deck!(game, deck_id)

    card_amount_by_ids =
      card_list
      |> String.split("\r\n")
      |> Enum.filter(&(&1 != ""))
      |> Enum.group_by(& &1)
      |> Enum.map(fn {id, items} -> {String.to_integer(id), Enum.count(items)} end)

    cards_by_id =
      CardDimension.Cards.list_by_ygo_id(
        player,
        Enum.map(card_amount_by_ids, fn {id, _} -> id end)
      )
      |> Enum.group_by(fn {model, _} -> model.ygo_id end, fn {model, _} -> model end)

    cards_to_add =
      Enum.reduce(card_amount_by_ids, [], fn {id, amount}, acc ->
        acc ++ Enum.take(cards_by_id[id] || [], amount)
      end)

    Decks.add_cards(game, deck, cards_to_add)

    conn |> redirect(to: "/ygo/decks/#{deck.id}")
  end
end
