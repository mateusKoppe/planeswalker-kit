defmodule Cli do
  def main(_args) do
    IO.inspect(_args)
    collection = Collection.get_collection("rav")
    IO.inspect(Pack.open_pack(collection))
  end
end
