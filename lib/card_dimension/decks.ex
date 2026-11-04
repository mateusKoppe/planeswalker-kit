defmodule CardDimension.Decks do
  @moduledoc """
  The Decks context.
  """

  import Ecto
  import Ecto.Query, warn: false
  alias CardDimension.Repo

  @doc """
  Returns the list of decks.

  ## Examples

      iex> list_decks()
      [%Deck{}, ...]

  """
  def list_decks(game) do
    deck_schema = game.deck_schema
    Repo.all(from(d in deck_schema, preload: :player))
  end

  @doc """
  Gets a single deck.

  Raises `Ecto.NoResultsError` if the Deck does not exist.

  ## Examples

      iex> get_deck!(123)
      %Deck{}

      iex> get_deck!(456)
      ** (Ecto.NoResultsError)

  """

  def get_deck!(game, id), do: Repo.get!(from(d in game.deck_schema, preload: [:cards]), id)

  def get_deck_types(game, id),
    do:
      from(deck_card in game.deck_card_schema,
        preload: :card_model,
        where: deck_card.deck_id == ^id
      )
      |> Repo.all()

  def get_deck_card!(game, deck_id, id),
    do:
      from(c in game.deck_card_schema, where: c.deck_id == ^deck_id)
      |> Repo.get!(id)

  @doc """
  Creates a deck.

  ## Examples

      iex> create_deck(%{field: value})
      {:ok, %Deck{}}

      iex> create_deck(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_deck(game, attrs) do
    deck_schema = game.deck_schema

    struct(deck_schema)
    |> deck_schema.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a deck.

  ## Examples

      iex> update_deck(deck, %{field: new_value})
      {:ok, %Deck{}}

      iex> update_deck(deck, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """

  def update_deck(game, deck, attrs) do
    deck
    |> game.deck_schema().changeset(attrs)
    |> Repo.update()
  end

  def add_cards(game, deck, cards) do
    # TODO: Check if cards are populated
    deck_cards_ids = Enum.map(deck.cards, & &1.id)
    cards_to_add = Enum.reject(cards, fn card -> card.id in deck_cards_ids end)

    Repo.transact(fn ->
      cards =
        Enum.map(cards_to_add, fn card ->
          game.deck_card_schema().changeset(struct(game.deck_card_schema()), %{
            type: :main,
            deck_id: deck.id,
            card_model_id: card.id
          })
          |> Repo.insert!()
        end)

      {:ok, cards}
    end)
  end

  # TODO: Add user protection for this sort of stuff
  def delete_card(deck_card) do
    Repo.delete(deck_card)
  end

  @doc """
  Deletes a deck.

  ## Examples

      iex> delete_deck(deck)
      {:ok, %Deck{}}

      iex> delete_deck(deck)
      {:error, %Ecto.Changeset{}}

  """

  def delete_deck(deck) do
    Repo.delete(deck)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking deck changes.

  ## Examples

      iex> change_deck(deck)
      %Ecto.Changeset{data: %Deck{}}

  """
  def change_deck(game, deck, attrs \\ %{}) do
    game.deck_schema().changeset(deck, attrs)
  end
end
