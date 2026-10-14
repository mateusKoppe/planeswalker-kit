defmodule CardDimensionWeb.Ygo.TradeController do
  use CardDimensionWeb, :controller
  alias CardDimension.Ygo.{CardModel, Card, Trade}

  alias CardDimension.Ygo
  alias CardDimension.Ygo.Trade

  def index(conn, _params) do
    # trades = Ygo.list_trades()
    trades = Trade.get_trades()
    |> Enum.map(fn (trade) ->
      %{trade | cards: Enum.map(trade.cards, fn card -> 
        %{id: card.id, model: card.card_model}
      end)}
    end)
    render(conn, :index, trades: trades)
  end

  def new(conn, _params) do
    changeset = Ygo.change_trade(%Trade{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"trade" => trade_params}) do
    case Ygo.create_trade(trade_params) do
      {:ok, trade} ->
        conn
        |> put_flash(:info, "Trade created successfully.")
        |> redirect(to: ~p"/ygo/trades/#{trade}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    trade = Ygo.get_trade!(id)
    render(conn, :show, trade: trade)
  end

  def edit(conn, %{"id" => id}) do
    trade = Ygo.get_trade!(id)
    changeset = Ygo.change_trade(trade)
    render(conn, :edit, trade: trade, changeset: changeset)
  end

  def update(conn, %{"id" => id, "trade" => trade_params}) do
    trade = Ygo.get_trade!(id)

    case Ygo.update_trade(trade, trade_params) do
      {:ok, trade} ->
        conn
        |> put_flash(:info, "Trade updated successfully.")
        |> redirect(to: ~p"/ygo/trades/#{trade}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, trade: trade, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    trade = Ygo.get_trade!(id)
    {:ok, _trade} = Ygo.delete_trade(trade)

    conn
    |> put_flash(:info, "Trade deleted successfully.")
    |> redirect(to: ~p"/ygo/trades")
  end
end
