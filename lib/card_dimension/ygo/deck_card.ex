defmodule CardDimension.Ygo.DeckCard do
  use Ecto.Schema
  alias CardDimension.Ygo.{Deck, Card}
  import Ecto.Changeset

  schema "ygo_deck_cards" do
    field :type, Ecto.Enum, values: [:main, :extra, :side, :maybe]
    belongs_to :deck, Deck
    belongs_to :card, Card, type: :string

    timestamps()
  end

  @doc false
  def changeset(deck_card, attrs) do
    deck_card
    |> cast(attrs, [:type, :deck_id, :card_id])
    |> validate_required([:type, :deck_id, :card_id])
  end
end
