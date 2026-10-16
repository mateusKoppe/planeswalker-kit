defmodule CardDimensionWeb.TradeController do
  use CardDimensionWeb, :controller

  def index(conn, _params) do
    game = conn.assigns.game_module
    IO.inspect(conn.assigns)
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

    put_view(conn, html: MyAppWeb.UserHTML, json: MyAppWeb.UserJSON)

    conn
    |> render(:index, trades: trades)
  end


  def create(conn, %{"trade" => trade_params}) do
    game = conn.assigns.game_module
    case game.create_trade(trade_params) do
      {:ok, trade} ->
        conn
        |> put_flash(:info, "Trade created successfully.")
        |> redirect(to: ~p"/mtg/trades/#{trade}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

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

  def delete(conn, %{"id" => id}) do
    game = conn.assigns.game_module
    trade = game.get_trade!(id)
    {:ok, _trade} = Mtg.delete_trade(trade)

    conn
    |> put_flash(:info, "Trade deleted successfully.")
    |> redirect(to: ~p"/mtg/trades")
  end
end
