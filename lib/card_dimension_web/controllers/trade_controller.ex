defmodule CardDimensionWeb.TradeController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    game = conn.assigns.game_module
    trade_module = Module.concat(game, Trade)

    trades =
      trade_module.get_trades()
      |> Enum.map(fn trade ->
        %{
          trade
          | cards:
              Enum.map(trade.cards, fn card ->
                %{id: card.id, model: card.card_model}
              end)
        }
      end)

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
        "player_last_change_id" => player_creator.id
      })

    redirect_to = fn trade -> Map.get(params, "redirect_to", "/#{game}/trades/#{trade.id}") end
    case game_module.create_trade(trade) do
      {:ok, trade} ->
        IO.inspect(trade)
        conn
        |> redirect(to: redirect_to.(trade))

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  # TODO: The cards need a way to confirm its origin, so if the owner changes the history is preserved
  def show(conn, %{"id" => id}) do
    game = conn.assigns.game_module
    trade = game.get_trade!(id)
    render(conn, :show, trade: trade)
  end

  def edit(conn, %{"id" => id}) do
    game = conn.assigns.game_module
    trade = game.get_trade!(id)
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
    redirect_to = Map.get(params, "redirect_to", "/#{game}/trades/#{trade_id}")
    game_module = conn.assigns.game_module

    # TODO: Should I add some kind of feedback here?
    game_module.add_card_to_trade(trade_id, card_id)

    conn |> redirect(to: redirect_to)
  end

  def delete_card(conn, %{"card" => card_id, "trade" => trade_id} = params) do
    game = conn.assigns.game
    redirect_to = Map.get(params, "redirect_to", "/#{game}/trades/#{trade_id}")
    game_module = conn.assigns.game_module

    game_module.remove_card_from_trade(trade_id, card_id)

    conn |> redirect(to: redirect_to)
  end
end
