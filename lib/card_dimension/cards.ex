defmodule CardDimension.Cards do
  import Ecto.Query, warn: false
  alias CardDimension.Repo
  alias CardDimension.Accounts.Player

  def get!(game, id), do: Repo.get!(game.card_schema(), id)

  def get_model!(game, id) do
    cards_query =
      from(card in game.card_schema(),
        order_by: [desc: card.inserted_at],
        where: is_nil(card.recycled_at),
        preload: :trades
      )

    Repo.get!(
      from(model in game.card_model_schema(),
        preload: [player_cards: ^cards_query]
      ),
      id
    )
  end

  def list(game, filter \\ %{}) do
    from(card in game.card_schema(),
      join: model in assoc(card, :card),
      join: product in assoc(model, :product),
      order_by: [desc: card.inserted_at, desc: product.released_at, asc: model.id],
      where: is_nil(card.recycled_at),
      group_by: [model.id],
      select: {model, count(card.id)}
    )
    |> then(fn query ->
      Enum.reduce(filter, query, fn {field, value}, query ->
        from([card, model] in query,
          where:
            ^case field do
              x when x in ["name", "description"] ->
                dynamic(
                  [card, model],
                  fragment("lower(?) like lower(?)", field(model, ^field), ^"%#{value}%")
                )

              x when x in ["type"] ->
                dynamic(
                  [card, model],
                  fragment("lower(?) like lower(?)", model.typeline, ^"%#{value}%")
                )

              x when x in ["printed"] ->
                dynamic(
                  [card, model],
                  not is_nil(card.printed_at) == ^value
                )

              x when x in ["color"] ->
                dynamic(
                  [card, model],
                  ## I hate this Mysql JSON SEARCH
                  fragment(
                    "JSON_SEARCH(JSON_EXTRACT(?, '$'), 'all', ?) IS NOT NULL",
                    model.colors,
                    ^value
                  )
                )

              x when x in ["player_id"] ->
                dynamic([card], field(card, ^field) == ^value)

              _ ->
                dynamic([card, model], field(model, ^field) == ^value)
            end
        )
      end)
    end)
    |> Repo.all()
  end

  def list_by_ygo_id(%Player{id: player_id}, ids) do
    from(model in CardDimension.Ygo.Card,
      join: copy in assoc(model, :player_cards),
      where: model.ygo_id in ^ids and copy.player_id == ^player_id,
      select: {model, copy}
    )
    |> Repo.all()
  end

  def list_player_copies(game, player_id, card_id) do
    cards_query =
      from(card in game.card_schema(),
        order_by: [desc: card.inserted_at],
        preload: :trades,
        where: card.player_id == ^player_id
      )

    Repo.get!(
      from(model in game.card_model_schema(),
        preload: [player_cards: ^cards_query]
      ),
      card_id
    )
  end

  def from_product(game, product_code) do
    from(model in game.card_model_schema(),
      join: product in assoc(model, :product),
      where: product.code == ^product_code,
      select: model
    )
    |> Repo.all()
  end

  def update_card_copy(game, card, attrs) do
    card
    |> game.card_schema().changeset(attrs)
    |> Repo.update()
  end
end
