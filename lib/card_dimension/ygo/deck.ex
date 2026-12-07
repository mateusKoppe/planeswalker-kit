defmodule CardDimension.Ygo.Deck do
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Ygo.{DeckCard, CardModel}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder, only: [:id, :name, :description, :player_id]}
  schema "ygo_decks" do
    field :name, :string
    field :description, :string

    belongs_to :player, Player, type: :string

    has_many :deck_cards, DeckCard, on_replace: :delete
    many_to_many :cards, CardModel, join_through: DeckCard

    timestamps()
  end

  def changeset(deck, attrs \\ %{}) do
    deck
    |> cast(attrs, [
      :name,
      :description,
      :player_id
    ])
    |> validate_required([
      :name,
      :player_id
    ])
  end
end
