defmodule CardDimension.Mtg do
  @moduledoc """
  """

  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Accounts.Player
  alias CardDimension.Mtg.{Card, CardModel, Product, Api, Trade, TradeCard}

  @doc """
  Returns the list of trades.

  ## Examples

      iex> list_trades()
      [%Trade{}, ...]

  """
  def list_trades do
    Repo.all(Trade)
  end

  @doc """
  Gets a single trade.

  Raises `Ecto.NoResultsError` if the Trade does not exist.

  ## Examples

      iex> get_trade!(123)
      %Trade{}

      iex> get_trade!(456)
      ** (Ecto.NoResultsError)

  """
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

  @doc """
  Creates a trade.

  ## Examples

      iex> create_trade(%{field: value})
      {:ok, %Trade{}}

      iex> create_trade(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_trade(attrs) do
    %Trade{}
    |> Trade.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a trade.

  ## Examples

      iex> update_trade(trade, %{field: new_value})
      {:ok, %Trade{}}

      iex> update_trade(trade, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_trade(%Trade{} = trade, attrs) do
    trade
    |> Trade.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a trade.

  ## Examples

      iex> delete_trade(trade)
      {:ok, %Trade{}}

      iex> delete_trade(trade)
      {:error, %Ecto.Changeset{}}

  """
  def delete_trade(%Trade{} = trade) do
    Repo.delete(trade)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking trade changes.

  ## Examples

      iex> change_trade(trade)
      %Ecto.Changeset{data: %Trade{}}

  """
  def change_trade(%Trade{} = trade, attrs \\ %{}) do
    Trade.changeset(trade, attrs)
  end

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

  def get_card!(id), do: Repo.get!(Card, id)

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
