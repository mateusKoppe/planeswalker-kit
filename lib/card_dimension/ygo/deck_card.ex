defmodule CardDimension.Ygo.DeckCard do
  use Ecto.Schema
  alias CardDimension.Ygo.{Deck, CardModel}
  import Ecto.Changeset

  schema "ygo_deck_cards" do
    field :type, Ecto.Enum, values: [:main, :extra, :side, :maybe]
    field :amount, :integer
    belongs_to :deck, Deck
    belongs_to :card_model, CardModel, type: :string

    timestamps()
  end

  @doc false
  def changeset(deck_card, attrs) do
    deck_card
    |> cast(attrs, [:type, :amount, :deck_id, :card_model_id])
    |> validate_required([:type, :deck_id, :card_model_id])
  end
end
