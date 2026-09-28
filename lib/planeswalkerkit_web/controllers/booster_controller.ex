defmodule PlaneswalkerkitWeb.BoosterController do
  use PlaneswalkerkitWeb, :controller

  def index(conn, %{"player" => player}) do
    pack =
      Pack.open_seeded_pack("dis", 123)

    formated_pack =
      pack
      |> Enum.map(&Card.cached_file_name(&1))

    render(conn, :index, pack: formated_pack)
  end

  def redeem_booster(conn, %{"code" => code, "player" => player}) do
    pack = Collection.open_seeded_pack(player, code)

    formated_pack =
      pack
      |> Enum.map(&Card.cached_file_name(&1))

    render(conn, :index, pack: formated_pack)
  end
end
