defmodule CardDimension.Ygo do
  @moduledoc """
  The Ygo context.
  """

  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Ygo.{Product, CardModel, Api}

  def code, do: :ygo
  def name, do: "Yu-Gi-Oh"
  def trade_schema, do: CardDimension.Ygo.Trade
  def trade_card_schema, do: CardDimension.Ygo.TradeCard
  def card_schema, do: CardDimension.Ygo.Card
  def card_model_schema, do: CardDimension.Ygo.CardModel
  def deck_schema, do: CardDimension.Ygo.Deck
  def deck_card_schema, do: CardDimension.Ygo.DeckCard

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
            |> Enum.reject(& is_nil(&1))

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
