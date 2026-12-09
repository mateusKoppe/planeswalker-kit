defmodule CardDimension.Mtg.Deck do
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Mtg.{DeckCard, Card}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder, only: [:id, :description, :player_id]}
  schema "mtg_decks" do
    field :name
    field :description

    belongs_to :player, Player, type: :string

    has_many :deck_cards, DeckCard, on_replace: :delete
    many_to_many :cards, Card, join_through: DeckCard

    timestamps()
  end

  def changeset(deck, params \\ %{}) do
    deck
    |> cast(params, [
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
