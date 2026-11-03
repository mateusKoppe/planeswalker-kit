defmodule CardDimension.Mtg do
  @moduledoc """
  """

  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Mtg.{CardModel, Product, Api}

  def code, do: :mtg
  def name, do: "Magic the Gathering"
  def trade_schema, do: CardDimension.Mtg.Trade
  def trade_card_schema, do: CardDimension.Mtg.TradeCard
  def card_schema, do: CardDimension.Mtg.Card
  def card_model_schema, do: CardDimension.Mtg.CardModel
  def deck_schema, do: CardDimension.Mtg.Deck
  def deck_card_schema, do: CardDimension.Mtg.DeckCard

  def save_set(set_code) do
    with {:ok, res_set} <- Api.get_set_info(set_code) do
      set = res_set.body

      raw_cards =
        Api.get_cards(%{"set" => set_code, "order" => "set", "unique" => "art"})

      {:ok, {_, cards}} =
        Repo.transact(fn ->
          set =
            Product.changeset_from_api(set)
            |> Repo.insert!()

          cards =
            raw_cards
            |> Enum.map(fn raw_card ->
              CardModel.changeset_from_api(set, raw_card)
              |> Repo.insert!()
            end)

          {:ok, {set, cards}}
        end)

      Enum.each(cards, &CardModel.cache_image/1)
    end
  end

  def save_set_images(set_code) do
    card_models =
      from(cm in CardModel,
        join: p in assoc(cm, :product),
        where: p.code == ^set_code
      )
      |> Repo.all()

    Enum.each(card_models, &CardModel.cache_image/1)
  end
end
