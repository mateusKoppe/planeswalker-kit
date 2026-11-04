defmodule CardDimension.Mtg.DeckCard do
  use Ecto.Schema
  alias CardDimension.Mtg.{Deck, CardModel}
  import Ecto.Changeset

  schema "mtg_deck_cards" do
    field :type, Ecto.Enum, values: [:main, :side, :maybe]
    field :amount, :integer
    belongs_to :deck, Deck
    belongs_to :card_model, CardModel, type: :string

    timestamps()
  end

  @doc false
  def changeset(ygo_trade_cards, attrs) do
    ygo_trade_cards
    |> cast(attrs, [:type, :deck_id, :card_model_id])
    |> validate_required([:type, :deck_id, :card_model_id])
  end
end
