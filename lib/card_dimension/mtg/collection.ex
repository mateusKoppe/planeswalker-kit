defmodule CardDimension.Mtg.Collection do
  alias CardDimension.Repo
  alias CardDimension.Mtg.{Collection, CardModel, Pack, BoosterPackToken}

  def generate_card_local_id() do
    pool = Enum.concat([?A..?Z, ?0..?9])

    1..4
    |> Enum.map(fn _ -> Enum.random(pool) end)
    |> List.to_string()
  end

  def log_opened_pack(token, player) do
    db_dir = Application.get_env(:card_dimension, CardDimension)[:db_dir]
    packs_log_file = Path.join([db_dir, "packs_logs.csv"])

    File.write!(packs_log_file, "#{token},#{player}\n", [:append])
  end

  def peek_seeded_pack(token) do
    with {:ok, %{seed: seed, expansion: expansion}} <- BoosterPackToken.verify(token) do
      {:ok, Pack.open_seeded_pack(expansion, seed)}
    else
      _ ->
        {:error, :invalid_code}
    end
  end

  ## TODO: Handle errors
  def open_seeded_pack(player, token) do
    {_status, %{seed: seed, expansion: expansion}} = BoosterPackToken.verify(token)
    pack_cards = Pack.open_seeded_pack(expansion, seed)

    try do
      Repo.transact(fn ->
        Enum.each(pack_cards, fn card_model ->
          Ecto.build_assoc(card_model, :cards)
          |> Ecto.Changeset.change(id: generate_card_local_id(), player_id: player.id)
          |> Repo.insert!()
        end)

        # log_opened_pack(token, player)

        {:ok, pack_cards}
      end)
    rescue
      error in MyXQL.Error ->
        if error.mysql.name == :ER_DUP_ENTRY do
          {:error, "Already opened"}
        else
          {:error, "database error"}
        end

      x ->
        IO.puts("TEST")
        IO.inspect(x)
    catch
      x -> IO.inspect(x)
    end
  end
end
