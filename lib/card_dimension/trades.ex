defmodule CardDimension.Trades do
  import Ecto.Query, warn: false
  alias CardDimension.Repo

  def list_trades(game) do
    from(game.trade_schema(),
      preload: [:player_creator, :player_target, :player_last_change, cards: :card_model],
      order_by: [desc: :updated_at]
    )
    |> Repo.all()
  end

  def get_trade!(game, id) do
    Repo.get!(
      from(game.trade_schema(),
        preload: [:player_last_change, trade_cards: [:from_player, card: [:card_model]]]
      ),
      id
    )
  end

  def get_open_trade(game, from: from_player_id, to: to_player_id) do
    from(trade in game.trade_schema(),
      preload: [:cards],
      where:
        (trade.status == "open" or trade.status == "draft") and
          ((trade.player_creator_id == ^from_player_id and trade.player_target_id == ^to_player_id) or
             (trade.player_target_id == ^from_player_id and
                trade.player_creator_id == ^to_player_id))
    )
    |> Repo.all()
  end

  def create_trade(game, attrs) do
    trade_schema = game.trade_schema()

    trade_schema.changeset(struct(trade_schema), attrs)
    |> Repo.insert()
  end

  def update_trade(game, trade, attrs) do
    trade_schema = game.trade_schema()

    trade_schema.changeset(trade, attrs)
    |> Repo.update()
  end

  def delete_trade(trade) do
    Repo.delete(trade)
  end

  def change_trade(game, trade, attrs \\ %{}) do
    trade_schema = game.trade_schema()

    trade_schema.changeset(trade, attrs)
  end
end
