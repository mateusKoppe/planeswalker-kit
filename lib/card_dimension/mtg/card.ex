defmodule CardDimension.Mtg.Card do
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Mtg.{CardModel, Trade, TradeCard}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder, only: [:id, :printed_at, :recycled_at, :card_model, :inserted_at ]}
  @primary_key {:id, :string, autogenerate: false}
  schema "mtg_cards" do
    field :printed_at, :utc_datetime
    field :recycled_at, :utc_datetime

    belongs_to :card_model, CardModel, type: :string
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
      :card_model_id,
      :player_id
    ])
    |> validate_required([
      :id,
      :card_model_id,
      :player_id
    ])
    |> unique_constraint([:id])
  end
end
