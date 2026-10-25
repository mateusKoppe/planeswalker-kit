defmodule CardDimensionWeb.BoosterController do
  alias CardDimension.Mtg.{Pack, Collection, BoosterPackToken}
  use CardDimensionWeb, :controller

  def index(conn, _) do
    pack =
      Pack.open_seeded_pack("dis", 123)

    render(conn, :index, pack: pack)
  end

  def show_booster(conn, params) do
    player = conn.assigns.current_scope.player
    token = Map.get(params, "token")

    with {:token, token} when not is_nil(token) <- {:token, token},
         {:ok, pack} <- Collection.peek_seeded_pack(token) do
      # TODO: Need to handle the already opened pack
      render(conn, :redeem, pack: pack, token: token, opened_pack: false)
    else
      {:token, nil} ->
        text(conn, "Token invalido")

      {:error, msg} ->
        text(conn, msg)
    end
  end

  def redeem_booster(conn, %{"token" => token}) do
    player = conn.assigns.current_scope.player

    with {:ok, pack} <- Collection.open_seeded_pack(player, token) do
      render(conn, :redeem, pack: pack, token: token, opened_pack: true)
    else
      {:token, nil} ->
        text(conn, "Token invalido")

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
          Pack.open_seeded_pack(CardDimension.Mtg.BoosterPackToken.id_to_expansion(set_id), seed)

        {:ok, qrcode} =
          url(~p"/mtg/boosters/redeem?token=#{token}")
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
