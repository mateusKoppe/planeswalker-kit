defmodule CardDimensionWeb.BoosterController do
  alias CardDimension.Mtg.{Pack, Card, Collection, BoosterPackToken}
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
        text(conn, "Invalid Token")

      {:player, nil} ->
        render(conn, :redeem_error, token: token)

      {:error, msg} ->
        text(conn, msg)
    end
  end

  def generate(conn, _params) do
    set_id = 4
    packs =
      Enum.map(1..14, fn _ ->
        %{token: token, seed: seed} = BoosterPackToken.generate(set_id)

        cards =
          Pack.open_seeded_pack(CardDimension.BoosterPackToken.id_to_expansion(set_id), seed)
          |> Enum.map(&Card.cached_file_name(&1))

        {:ok, qrcode} =
          url(~p"/boosters/redeem?token=#{token}")
          |> QRCode.create()
          |> QRCode.render()
          |> QRCode.to_base64()

        %{qrcode: qrcode, token: token, cards: cards}
      end)

    conn
    |> put_root_layout(false)
    |> render(:generate,
      layout: {CardDimensionWeb.Layouts, "a4"},
      packs: packs
    )
  end
end
