defmodule CardDimension.YgoTest do
  use CardDimension.DataCase

  alias CardDimension.Ygo

  describe "trades" do
    alias CardDimension.Ygo.Trade

    import CardDimension.YgoFixtures

    @invalid_attrs %{description: nil}

    test "list_trades/0 returns all trades" do
      trade = trade_fixture()
      assert Ygo.list_trades() == [trade]
    end

    test "get_trade!/1 returns the trade with given id" do
      trade = trade_fixture()
      assert Ygo.get_trade!(trade.id) == trade
    end

    test "create_trade/1 with valid data creates a trade" do
      valid_attrs = %{description: "some description"}

      assert {:ok, %Trade{} = trade} = Ygo.create_trade(valid_attrs)
      assert trade.description == "some description"
    end

    test "create_trade/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Ygo.create_trade(@invalid_attrs)
    end

    test "update_trade/2 with valid data updates the trade" do
      trade = trade_fixture()
      update_attrs = %{description: "some updated description"}

      assert {:ok, %Trade{} = trade} = Ygo.update_trade(trade, update_attrs)
      assert trade.description == "some updated description"
    end

    test "update_trade/2 with invalid data returns error changeset" do
      trade = trade_fixture()
      assert {:error, %Ecto.Changeset{}} = Ygo.update_trade(trade, @invalid_attrs)
      assert trade == Ygo.get_trade!(trade.id)
    end

    test "delete_trade/1 deletes the trade" do
      trade = trade_fixture()
      assert {:ok, %Trade{}} = Ygo.delete_trade(trade)
      assert_raise Ecto.NoResultsError, fn -> Ygo.get_trade!(trade.id) end
    end

    test "change_trade/1 returns a trade changeset" do
      trade = trade_fixture()
      assert %Ecto.Changeset{} = Ygo.change_trade(trade)
    end
  end
end
