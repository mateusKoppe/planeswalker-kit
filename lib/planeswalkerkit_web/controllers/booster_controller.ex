defmodule PlaneswalkerkitWeb.BoosterController do
  use PlaneswalkerkitWeb, :controller

  def index(conn, _) do
    pack =
      Pack.open_seeded_pack("dis", 123)

    formated_pack =
      pack
      |> Enum.map(&Card.cached_file_name(&1))

    render(conn, :index, pack: formated_pack)
  end

  def redeem_booster(conn, %{"code" => code, "player" => player}) do
    case Collection.open_seeded_pack(player, code) do
      {:ok, pack} ->
        formated_pack =
          pack
          |> Enum.map(&Card.cached_file_name(&1))

        render(conn, :index, pack: formated_pack)

      {:error, msg} ->
        text(conn, msg)
    end
  end

  def generate(conn, _params) do
    packs =
      Enum.map(1..4, fn _ ->
        pack_token = BoosterPackToken.generate(1)

        {:ok, image} =
          "http://localhost:4000/boosters/redeem?code=#{pack_token}"
            |> QRCode.create()
            |> QRCode.render()
            |> QRCode.to_base64()

        image
      end)

    conn
    |> put_root_layout(false)
    |> render(:generate, layout: {PlaneswalkerkitWeb.Layouts, "a4"}, packs: packs)
  end
end
