defmodule CardDimension.DecksFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `CardDimension.Decks` context.
  """

  @doc """
  Generate a deck.
  """
  def deck_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        description: "some description",
        name: "some name"
      })

    {:ok, deck} = CardDimension.Decks.create_deck(scope, attrs)
    deck
  end

  @doc """
  Generate a deck.
  """
  def deck_fixture(attrs \\ %{}) do
    {:ok, deck} =
      attrs
      |> Enum.into(%{
        description: "some description",
        name: "some name"
      })
      |> CardDimension.Decks.create_deck()

    deck
  end
end
