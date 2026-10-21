defmodule CardDimension.Ygo.Trade do
  import Ecto.Changeset
  import Ecto.Query
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{Trade, Card, TradeCard}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder,
           only: [:id, :description, :player_creator, :player_target, :player_last_change, :cards]}
  schema "ygo_trades" do
    field :description
    field :status

    belongs_to :player_creator, Player
    belongs_to :player_target, Player
    belongs_to :player_last_change, Player
    has_many :trade_cards, TradeCard
    many_to_many :cards, Card, join_through: TradeCard

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :description,
      :status,
      :player_creator_id,
      :player_last_change_id,
      :player_target_id
    ])
    |> validate_required([
      :description,
      :player_creator_id,
      :player_last_change_id,
      :player_target_id
    ])
  end

  def get_trades() do
    from(Trade,
      preload: [:player_creator, :player_target, :player_last_change, cards: :card_model],
      order_by: [desc: :updated_at]
    )
    |> Repo.all()
  end

  def get_open_trade_from(from: player_from_id, to: player_to_id) do
    from(trade in Trade,
      preload: [:cards],
      where:
        (trade.status == "open" or trade.status == "draft") and
          ((trade.player_creator_id == ^player_from_id and trade.player_target_id == ^player_to_id) or
             (trade.player_target_id == ^player_from_id and
                trade.player_creator_id == ^player_to_id))
    )
    |> Repo.all()
  end
end
