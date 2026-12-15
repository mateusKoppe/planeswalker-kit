defmodule CardDimension.Trades do
  import Ecto.Query, warn: false
  alias CardDimension.Repo

  def list_trades(game) do
    from(game.trade_schema(),
      preload: [
        :player_creator,
        :player_target,
        :player_last_change,
        trade_cards: [player_card: :card]
      ],
      order_by: [desc: :updated_at]
    )
    |> Repo.all()
  end

  def list_player_trades(game, player) do
    from(trade in game.trade_schema(),
      preload: [
        :player_creator,
        :player_target,
        :player_last_change,
        trade_cards: [player_card: :card]
      ],
      order_by: [desc: :updated_at],
      where: trade.player_creator_id == ^player.id or trade.player_target_id == ^player.id
    )
    |> Repo.all()
  end

  def list_player_open_trades!(game, player) do
    from(trade in game.trade_schema(),
      preload: [
        :player_cards,
        trade_cards: [player_card: :card]
      ],
      where:
        trade.status in [:open, :draft] and
          ^player.id in [trade.player_creator_id, trade.player_target_id]
    )
    |> Repo.all()
  end

  def get_trade!(game, id) do
    Repo.get!(
      from(game.trade_schema(),
        preload: [:player_last_change, trade_cards: [:from_player, player_card: [:card]]]
      ),
      id
    )
  end

  def get_open_trade(game, from: from_player_id, to: to_player_id) do
    from(trade in game.trade_schema(),
      preload: [:player_cards],
      where:
        trade.status in [:open, :draft] and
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
    card_schema = game.card_schema()
    player_creator_id = trade.player_creator_id
    player_target_id = trade.player_target_id

    Repo.transact(fn ->
      trade =
        trade_schema.changeset(trade, attrs)
        |> Repo.update!()

      if trade.status == :approved do
        Enum.each(trade.trade_cards, fn trade_card ->
          card = trade_card.player_card

          card_schema.changeset(card, %{
            player_id:
              case card.player_id do
                ^player_creator_id -> player_target_id
                ^player_target_id -> player_creator_id
              end
          })
          |> Repo.update!()
        end)
      end

      {:ok, trade}
    end)
  end

  def delete_trade(trade) do
    Repo.delete(trade)
  end

  def change_trade(game, trade, attrs \\ %{}) do
    trade_schema = game.trade_schema()

    trade_schema.changeset(trade, attrs)
  end

  # TODO: Do not create duplicates (Can use compose primary key as well)
  def add_card_to_trade(game, trade, card, player) do
    trade_schema = game.trade_schema()
    trade_card_schema = game.trade_card_schema()

    trade_card_schema.changeset(struct(trade_card_schema), %{
      trade_id: trade.id,
      player_card_id: card.id,
      from_player_id: card.player_id
    })
    |> Repo.insert!()

    Repo.update!(
      trade_schema.changeset(
        trade,
        %{player_last_change_id: player.id, status: "draft"}
      )
    )
  end

  def remove_card_from_trade(game, trade, card, player) do
    trade_schema = game.trade_schema()
    trade_card_schema = game.trade_card_schema()

    from(tc in trade_card_schema,
      where: tc.trade_id == ^trade.id and tc.player_card_id == ^card.id
    )
    |> Repo.delete_all()

    Repo.update!(
      trade_schema.changeset(
        trade,
        %{player_last_change_id: player.id, status: "draft"}
      )
    )
  end
end
