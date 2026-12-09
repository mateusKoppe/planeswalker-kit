defmodule CardDimension.Mtg.TradeCard do
  use Ecto.Schema
  alias CardDimension.Mtg.{Trade, PlayerCard}
  import Ecto.Changeset

  schema "mtg_trade_cards" do
    belongs_to :trade, Trade
    belongs_to :player_card, PlayerCard, type: :string
    belongs_to :from_player, CardDimension.Accounts.Player, type: :string

    timestamps()
  end

  @doc false
  def changeset(ygo_trade_cards, attrs) do
    ygo_trade_cards
    |> cast(attrs, [:trade_id, :player_card_id, :from_player_id])
    |> validate_required([:trade_id, :player_card_id, :from_player_id])
  end
end
