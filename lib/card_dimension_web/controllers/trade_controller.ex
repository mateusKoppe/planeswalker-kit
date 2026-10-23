defmodule CardDimensionWeb.TradeController do
  use CardDimensionWeb, :controller

  alias CardDimension.{Cards, Trades}

  def index(conn, _params) do
    game = conn.assigns.game_module

    trades = Trades.list_trades(game)

    conn
    |> render(:index, trades: trades)
  end

  def create(conn, %{"trade" => trade_params} = params) do
    player_creator = conn.assigns.current_scope.player
    game = conn.assigns.game
    game_module = conn.assigns.game_module

    trade =
      trade_params
      |> Map.merge(%{
        "player_creator_id" => player_creator.id,
        "player_last_change_id" => player_creator.id,
        "from_player_id" => player_creator.id
      })

    redirect_to = fn trade -> Map.get(params, "redirect_to", "/#{game}/trades/#{trade.id}") end

    case Trades.create_trade(game_module, trade) do
      {:ok, trade} ->
        conn
        |> redirect(to: redirect_to.(trade))

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  # TODO: The cards need a way to confirm its origin, so if the owner changes the history is preserved
  def show(conn, %{"id" => id}) do
    game = conn.assigns.game_module

    trade = Trades.get_trade!(game, id)

    players_cards =
      trade.trade_cards
      |> Enum.group_by(fn card -> card.from_player.nickname end)

    render(conn, :show, trade: trade, players_cards: players_cards)
  end

  def edit(conn, %{"id" => id}) do
    game = conn.assigns.game_module
    trade = Trades.get_trade!(game, id)
    changeset = game.change_trade(trade)
    render(conn, :edit, trade: trade, changeset: changeset)
  end

  def update(conn, %{"id" => id, "trade" => trade_params}) do
    game = conn.assigns.game_module
    trade = game.get_trade!(id)

    case game.update_trade(trade, trade_params) do
      {:ok, trade} ->
        conn
        |> put_flash(:info, "Trade updated successfully.")
        |> redirect(to: ~p"/mtg/trades/#{trade}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, trade: trade, changeset: changeset)
    end
  end

  def add_card(conn, %{"card" => card_id, "trade" => trade_id} = params) do
    game = conn.assigns.game
    game_module = conn.assigns.game_module
    player = conn.assigns.current_scope.player

    redirect_to = Map.get(params, "redirect_to", "/#{game}/trades/#{trade_id}")

    trade = Trades.get_trade!(game_module, trade_id)
    card = Cards.get!(game_module, card_id)

    Trades.add_card_to_trade(game_module, trade, card, player)

    conn |> redirect(to: redirect_to)
  end

  def delete_card(conn, %{"card" => card_id, "trade" => trade_id} = params) do
    game = conn.assigns.game
    game_module = conn.assigns.game_module
    player = conn.assigns.current_scope.player

    redirect_to = Map.get(params, "redirect_to", "/#{game}/trades/#{trade_id}")

    trade = Trades.get_trade!(game_module, trade_id)
    card = Cards.get!(game_module, card_id)

    Trades.remove_card_from_trade(game_module, trade, card, player)

    conn |> redirect(to: redirect_to)
  end
end
