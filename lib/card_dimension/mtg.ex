defmodule CardDimension.Mtg do
  @moduledoc """
  """

  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Mtg.{Card, CardModel, Product, Api}

  def list_cards(player_id) do
    from(card in Card,
      join: model in assoc(card, :card_model),
      join: product in assoc(model, :product),
      where: card.player_id == ^player_id,
      order_by: [desc: product.id, asc: model.number],
      select: model
    )
    |> Repo.all()
  end

  def update_card(%Card{} = card, attrs) do
    card
    |> Card.changeset(attrs)
    |> Repo.update()
  end

  def change_card(%Card{} = card, attrs \\ %{}) do
    Card.changeset(card, attrs)
  end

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
