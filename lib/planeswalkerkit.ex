defmodule Planeswalkerkit do
  @moduledoc """
  Documentation for `Planeswalkerkit`.
  """

  def main(_args) do
    collection = Collection.get_collection("rav")
    IO.inspect(Pack.open_pack(collection))
  end
end
