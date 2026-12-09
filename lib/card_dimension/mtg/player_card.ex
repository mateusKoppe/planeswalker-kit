defmodule CardDimension.Mtg.PlayerCard do
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Mtg.{Card, Trade, TradeCard}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder, only: [:id, :card_id, :player_id, :printed_at, :recycled_at, :inserted_at ]}
  @primary_key {:id, :string, autogenerate: false}
  schema "player_mtg_cards" do
    field :printed_at, :utc_datetime
    field :recycled_at, :utc_datetime

    belongs_to :card, Card, type: :string
    belongs_to :player, Player, type: :string
    many_to_many :trades, Trade, join_through: TradeCard

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :id,
      :printed_at,
      :recycled_at,
      :card_id,
      :player_id
    ])
    |> validate_required([
      :id,
      :card_id,
      :player_id
    ])
    |> unique_constraint([:id])
  end
end
