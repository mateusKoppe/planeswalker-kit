defmodule CardDimension.Ygo do
  @moduledoc """
  The Ygo context.
  """

  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Accounts.Player
  alias CardDimension.Ygo.{Trade, TradeCard, Product, CardModel, Api, Card}

  def trade_schema, do: Trade

  def get_card!(id), do: Repo.get!(Card, id)

  # TODO: Do not create duplicates (Can use compose primary key as well)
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

  def list_cards(player_id) do
    Card.get_collection(player_id)
  end

  def list_player_card_copies(player_id, card_id) do
    from(model in CardModel,
      join: card in assoc(model, :cards),
      preload: [cards: {card, [:trades]}],
      where: card.player_id == ^player_id
    )
    |> Repo.get(card_id)
  end

  def save_set(set_name, type) do
    with {:ok, res_info} <- Api.get_sets_info(),
         {:ok, res_cards} <- Api.get_set_cards(set_name) do
      set_info =
        res_info.body
        |> Enum.find(&(&1["set_name"] == set_name))

      {:ok, {_, cards}} =
        Repo.transact(fn ->
          set =
            Product.changeset_from_api(type, set_info)
            |> Repo.insert!()

          cards =
            res_cards.body["data"]
            |> Enum.map(fn raw_card ->
              change_set = CardModel.changeset_from_api(raw_card, set)
              ## Some sets have invalid set-codes, like Europe Magic Ruler
              if Map.has_key?(change_set.changes, :id), do: Repo.insert!(change_set)
            end)

          {:ok, {set, cards}}
        end)

      Enum.each(cards, &CardModel.cache_image/1)
    end
  end

  def save_set_images(set_name) do
    card_models =
      from(cm in CardModel,
        join: p in assoc(cm, :product),
        where: p.name == ^set_name
      )
      |> Repo.all()

    Enum.each(card_models, &CardModel.cache_image/1)
  end
end
