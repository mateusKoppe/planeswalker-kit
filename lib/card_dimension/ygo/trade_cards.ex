defmodule CardDimension.Ygo.TradeCards do
  use Ecto.Schema
  import Ecto.Changeset

  # TODO: Remove plural
  schema "ygo_trades_cards" do
    field :trade_id, :id
    field :card_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ygo_trade_cards, attrs, player_scope) do
    ygo_trade_cards
    |> cast(attrs, [])
    |> validate_required([])
    |> put_change(:player_id, player_scope.player.id)
  end
end
