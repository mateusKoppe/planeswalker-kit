defmodule PlaneswalkerkitWeb.BoosterController do
  use PlaneswalkerkitWeb, :controller

  def index(conn, %{"player" => player}) do
    pack =
      Pack.open_packs("dis", 1)
      |> hd()

    formated_pack = pack
      |> Enum.map(& Card.cached_file_name(&1))

    render(conn, :index, pack: formated_pack)
  end
end
