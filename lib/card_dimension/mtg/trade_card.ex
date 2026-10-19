defmodule CardDimension.Mtg.TradeCard do
  use Ecto.Schema
  import Ecto.Changeset

  # TODO: Remove plural
  schema "mtg_trades_cards" do
    field :trade_id, :id
    field :card_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(mtg_trade_cards, attrs, player_scope) do
    mtg_trade_cards
    |> cast(attrs, [])
    |> validate_required([])
    |> put_change(:player_id, player_scope.player.id)
  end
end
