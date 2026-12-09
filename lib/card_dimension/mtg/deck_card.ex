defmodule CardDimension.Mtg.DeckCard do
  use Ecto.Schema
  alias CardDimension.Mtg.{Deck, Card}
  import Ecto.Changeset

  schema "mtg_deck_cards" do
    field :type, Ecto.Enum, values: [:main, :side, :maybe]
    belongs_to :deck, Deck
    belongs_to :card, Card, type: :string

    timestamps()
  end

  @doc false
  def changeset(ygo_trade_cards, attrs) do
    ygo_trade_cards
    |> cast(attrs, [:type, :deck_id, :card_id])
    |> validate_required([:type, :deck_id, :card_id])
  end
end
