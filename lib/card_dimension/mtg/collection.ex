defmodule CardDimension.Mtg.Collection do
  alias CardDimension.Mtg.{Collection, CardModel, Pack, BoosterPackToken}


  def generate_card_local_id() do
    pool = Enum.concat([?A..?Z, ?0..?9])

    1..4
    |> Enum.map(fn _ -> Enum.random(pool) end)
    |> List.to_string()
  end

  def get_card_file_name(
        %{"set" => set, "collector_number" => collector_number, "name" => name},
        opts \\ []
      ) do
    with_id = Keyword.get(opts, :with_id, true)
    id = if with_id, do: " (#{generate_card_local_id()})", else: ""
    "#{String.upcase(set)}-#{String.pad_leading(collector_number, 3, "0")} - #{sanitize_filename(name)}#{id}.png"
  end

  def sanitize_filename(filename) do
    filename
    |> String.replace("//", "_,,_")
    |> String.replace(":", "_.._")
  end

  def save_cards(cards, folder, opts \\ []) do
    File.mkdir_p(folder)

    with_id = Keyword.get(opts, :with_id, true)

    Enum.each(cards, fn card ->
      filepath = Path.join(folder, Collection.get_card_file_name(card, with_id: with_id))
      image = CardModel.get_image(card)
      File.write(filepath, image)
    end)
  end

  ## TODO: Handle invalid format
  def card_file_to_name(card_file) do
    regex = ~r/^(?<set>[A-Z]{3})-(?<collector_number>\d{3}) - (?<name>.+) \([A-Z0-9]{4}\)!?\.png/i
    card_info = Regex.named_captures(regex, card_file)
    "#{card_info["name"]} (#{card_info["set"]}) #{card_info["collector_number"]}"
  end

  def get_card_list(folder, options \\ []) do
    skip_printed = Keyword.get(options, :only_printed, false)

    png_files =
      Path.wildcard("#{folder}/**/*.png")
      |> Enum.reject(fn card ->
        printed = String.contains?(card, ")!.png")
        skip_printed && printed
      end)

    cards_path_list =
      Enum.map(png_files, fn file ->
        file_path_list =
          String.split(file, "/")
          |> tl()

        {file_name, path_list} = List.pop_at(file_path_list, -1)

        [Enum.join(path_list, "/"), card_file_to_name(file_name)]
      end)

    card_bucket = Enum.group_by(cards_path_list, &hd(&1), &tl(&1))

    Enum.reduce(card_bucket, "", fn {key, value}, acc ->
      header =
        case {key, acc} do
          {"", ""} -> "Deck\n"
          {_, ""} -> "#{key}\n"
          _ -> "#{acc}\n\n#{key}\n"
        end

      "#{header}#{Enum.join(value, "\n")}"
    end)
  end

  def is_pack_available(token) do
    db_dir = Application.get_env(:card_dimension, CardDimension)[:db_dir]
    packs_log_file = Path.join([db_dir, "packs_logs.csv"])

    if File.exists?(packs_log_file) do
      packs_log_file
      |> File.stream!()
      |> Enum.all?(&(not String.contains?(&1, token)))
    else
      ## If logs don't exist it can open everything
      true
    end
  end

  def log_opened_pack(token, player) do
    db_dir = Application.get_env(:card_dimension, CardDimension)[:db_dir]
    packs_log_file = Path.join([db_dir, "packs_logs.csv"])

    File.write!(packs_log_file, "#{token},#{player}\n", [:append])
  end

  ## TODO: Handle errors
  def open_seeded_pack(player, token) do
    {_status, %{seed: seed, expansion: expansion}} = BoosterPackToken.verify(token)
    pack = Pack.open_seeded_pack(expansion, seed)

    can_open = is_pack_available(token)

    if can_open do
      cards_dir = Application.get_env(:card_dimension, CardDimension)[:cards_dir]
      booster_dir = Path.join([cards_dir, player, "boosters", token])
      File.mkdir_p(booster_dir)

      Enum.each(pack, fn card ->
        filename = get_card_file_name(card)
        image = CardModel.get_image(card)

        File.write!(Path.join([booster_dir, filename]), image)
      end)

      log_opened_pack(token, player)

      {:ok, pack}
    else
      {:error, "Already opened"}
    end
  end
end
