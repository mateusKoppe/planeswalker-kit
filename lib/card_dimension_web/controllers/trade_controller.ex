defmodule CardDimensionWeb.TradeController do
  use CardDimensionWeb, :controller

  alias CardDimension.{Cards, Trades}

  def index(conn, _params) do
    game = conn.assigns.game
    players = CardDimension.Accounts.list_players()

    trades =
      with player_profile when not is_nil(player_profile) <- conn.assigns.player_profile do
        Trades.list_player_trades(game, player_profile)
      else
        nil -> Trades.list_trades(game)
      end

    conn
    |> render(:index, trades: trades, players: players)
  end

  def create(conn, %{"trade" => trade_params} = params) do
    player_creator = conn.assigns.current_scope.player
    game = conn.assigns.game

    trade =
      trade_params
      |> Map.merge(%{
        "player_creator_id" => player_creator.id,
        "player_last_change_id" => player_creator.id,
        "from_player_id" => player_creator.id
      })

    redirect_to = fn trade ->
      Map.get(params, "redirect_to", "/#{game.code()}/trades/#{trade.id}")
    end

    case Trades.create_trade(game, trade) do
      {:ok, trade} ->
        conn
        |> redirect(to: redirect_to.(trade))

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    game = conn.assigns.game

    trade = Trades.get_trade!(game, id)

    players_cards =
      trade.trade_cards
      |> Enum.group_by(fn card -> card.from_player.nickname end)

    render(conn, :show, trade: trade, players_cards: players_cards)
  end

  def update(conn, %{"id" => id, "trade" => trade_params}) do
    game = conn.assigns.game
    player = conn.assigns.current_scope.player
    trade = Trades.get_trade!(game, id)

    trade_params = Map.put(trade_params, "player_last_change_id", player.id)

    case Trades.update_trade(game, trade, trade_params) do
      {:ok, trade} ->
        conn
        ## TODO: Fix by game
        |> redirect(to: ~p"/#{game.code()}/trades/#{trade}")

      ## TODO: Handle Trade error
      {:error, %Ecto.Changeset{} = changeset} ->
        json(conn, changeset: changeset)
    end
  end

  def add_card(conn, %{"card" => card_id, "trade" => trade_id} = params) do
    game = conn.assigns.game
    player = conn.assigns.current_scope.player

    trade = Trades.get_trade!(game, trade_id)
    card = Cards.get!(game, card_id)

    Trades.add_card_to_trade(game, trade, card, player)

    redirect_to = Map.get(params, "redirect_to", "/#{game.code()}/trades/#{trade_id}")
    conn |> redirect(to: redirect_to)
  end

  def delete_card(conn, %{"card" => card_id, "trade" => trade_id} = params) do
    game = conn.assigns.game
    player = conn.assigns.current_scope.player

    redirect_to = Map.get(params, "redirect_to", "/#{game.code()}/trades/#{trade_id}")

    trade = Trades.get_trade!(game, trade_id)
    card = Cards.get!(game, card_id)

    Trades.remove_card_from_trade(game, trade, card, player)

    conn |> redirect(to: redirect_to)
  end
end
