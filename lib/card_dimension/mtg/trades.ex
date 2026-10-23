defmodule CardDimension.Mtg.Trades do
  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Accounts.Player
  alias CardDimension.Mtg.{Card, CardModel, Product, Api, Trade, TradeCard}

  def list_trades do
    Repo.all(Trade)
  end

  def get_trade!(id),
    do:
      Repo.get!(
        from(Trade,
          preload: [:player_last_change, trade_cards: [:from_player, card: [:card_model]]]
        ),
        id
      )

  def get_open_trade(from: from_player_id, to: to_player_id) do
    Trade.get_open_trade_from(from: from_player_id, to: to_player_id)
  end

  def create_trade(attrs) do
    %Trade{}
    |> Trade.changeset(attrs)
    |> Repo.insert()
  end

  def update_trade(%Trade{} = trade, attrs) do
    trade
    |> Trade.changeset(attrs)
    |> Repo.update()
  end

  def delete_trade(%Trade{} = trade) do
    Repo.delete(trade)
  end

  def change_trade(%Trade{} = trade, attrs \\ %{}) do
    Trade.changeset(trade, attrs)
  end

  def add_card_to_trade(%Trade{} = trade, %Card{} = card, %Player{} = player) do
    TradeCard.changeset(%TradeCard{}, %{
      trade_id: trade.id,
      card_id: card.id,
      from_player_id: card.player_id
    })
    |> Repo.insert()

    Repo.update!(
      Trade.changeset(
        trade,
        %{player_last_change_id: player.id, status: "draft"}
      )
    )
  end

  def remove_card_from_trade(%Trade{} = trade, %Card{} = card, %Player{} = player) do
    from(tc in TradeCard,
      where: tc.trade_id == ^trade.id and tc.card_id == ^card.id
    )
    |> Repo.delete_all()

    Repo.update!(
      Trade.changeset(
        trade,
        %{player_last_change_id: player.id, status: "draft"}
      )
    )
  end
end
