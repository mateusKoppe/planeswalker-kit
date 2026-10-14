defmodule CardDimension.YgoFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `CardDimension.Ygo` context.
  """

  @doc """
  Generate a trade.
  """
  def trade_fixture(attrs \\ %{}) do
    {:ok, trade} =
      attrs
      |> Enum.into(%{
        description: "some description"
      })
      |> CardDimension.Ygo.create_trade()

    trade
  end
end
