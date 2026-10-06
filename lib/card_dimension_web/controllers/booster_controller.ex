defmodule CardDimensionWeb.BoosterController do
  alias CardDimension.{Pack, Card, Collection}
  use CardDimensionWeb, :controller

  def index(conn, _) do
    pack =
      Pack.open_seeded_pack("dis", 123)

    formated_pack =
      pack
      |> Enum.map(&Card.cached_file_name(&1))

    render(conn, :index, pack: formated_pack)
  end

  def redeem_booster(conn, params) do
    player = Map.get(params, "player")
    token = Map.get(params, "token")

    with {:token, token} when not is_nil(token) <- {:token, token},
         {:player, player} when not is_nil(player) <- {:player, player},
         {:ok, pack} <- Collection.open_seeded_pack(player, token) do
      formated_pack =
        pack
        |> Enum.map(&Card.cached_file_name(&1))

      render(conn, :index, pack: formated_pack)
    else
      {:token, nil} ->
        text(conn, "Invalid Code")

      {:player, nil} ->
        render(conn, :redeem_error)

      {:error, msg} ->
        text(conn, msg)
    end
  end

  def generate(conn, _params) do
    pack_sample =
      Pack.open_packs("gpt", 1)
      |> hd()
      |> Enum.map(&Card.cached_file_name(&1))

    packs =
      Enum.map(1..15, fn _ ->
        # pack_token = BoosterPackToken.generate(1)
        # IO.puts("Generated pack: #{pack_token}")

        # {:ok, image} =
        #   "http://localhost:4000/boosters/redeem?token=#{pack_token}"
        #   |> QRCode.create()
        #   |> QRCode.render()
        #   |> QRCode.to_base64()

        # image

        Pack.open_packs("gpt", 1)
        |> hd()
        |> Enum.map(&Card.cached_file_name(&1))
      end)

    conn
    |> put_root_layout(false)
    |> render(:generate,
      layout: {CardDimensionWeb.Layouts, "a4"},
      packs: packs,
      pack_sample: pack_sample
    )
  end
end
