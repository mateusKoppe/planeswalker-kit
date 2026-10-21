defmodule CardDimension.Ygo.TradeCard do
  use Ecto.Schema
  alias CardDimension.Ygo.{Trade, Card}
  import Ecto.Changeset

  # TODO: Remove plural
  schema "ygo_trades_cards" do
    belongs_to :trade, Trade
    belongs_to :card, Card, type: :string
    belongs_to :from_player, CardDimension.Accounts.Player

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ygo_trade_cards, attrs) do
    ygo_trade_cards
    |> cast(attrs, [:trade_id, :card_id, :from_player_id])
    |> validate_required([:trade_id, :card_id, :from_player_id])
  end
end
