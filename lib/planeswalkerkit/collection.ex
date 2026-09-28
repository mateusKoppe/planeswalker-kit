defmodule Collection do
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
    "#{String.upcase(set)}-#{String.pad_leading(collector_number, 3, "0")} - #{name}#{id}.png"
  end

  def sanitize_filename(filename) do
    filename
    |> String.replace("//", "_,,_")
    |> String.replace(":", "_.._")
  end

  ## TODO: Handle errors
  def download_images(image_bucket) do
    Enum.each(image_bucket, fn {image_uri, files} ->
      image_blob = Scryfall.get_image(image_uri)

      files
      |> Enum.map(&Collection.sanitize_filename/1)
      |> Enum.each(fn file ->
        File.write!(file, image_blob)
        IO.puts("#{file} saved")
      end)
    end)
  end

  def save_cards(cards, folder, opts \\ []) do
    File.mkdir_p(folder)

    with_id = Keyword.get(opts, :with_id, true)

    to_download =
      Enum.map(
        cards,
        &{&1["image_uri"], "#{folder}/#{Collection.get_card_file_name(&1, with_id: with_id)}"}
      )
      |> Enum.group_by(fn {key, _} -> key end, fn {_, value} -> value end)

    download_images(to_download)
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

  def save_card_list(file) do
    text_list = File.read!(file)
    regex = ~r/(?<name>.+) \((?<set>[A-Z0-0]{3})\) (?<collector_number>\d{3})/i

    to_fetch_bucket =
      String.split(text_list, "\n")
      |> Enum.reduce({"", []}, fn line, {header, list} ->
        case {header, line} do
          {"", _} ->
            {line, list}

          {_, ""} ->
            {"", list}

          _ ->
            {header, list ++ [Regex.named_captures(regex, line) |> Map.put("folder", header)]}
        end
      end)
      |> elem(1)
      |> Enum.group_by(& &1["set"])
      |> Map.new(fn {set, cards} -> {set, Enum.group_by(cards, & &1["collector_number"])} end)

    images_to_download =
      Enum.flat_map(to_fetch_bucket, fn {set, set_cards} ->
        card_image_bucket =
          Scryfall.get_cards(%{"set" => set, "unique" => "prints"})
          |> Map.new(
            &{String.pad_leading(&1["collector_number"], 3, "0"), &1["image_uris"]["png"]}
          )

        Map.new(set_cards, fn {cn, cards} ->
          {card_image_bucket[cn], Enum.map(cards, &"#{&1["folder"]}/#{get_card_file_name(&1)}")}
        end)
      end)

    download_images(images_to_download)
  end

  def open_seeded_pack(player, token) do
    {status, %{seed: seed, expansion: expansion}} = BoosterPackToken.verify(token)
    pack = Pack.open_seeded_pack(expansion, seed)

    cards_dir = Application.get_env(:planeswalkerkit, Planeswalkerkit)[:cards_folder]
    booster_dir = Path.join([cards_dir, player, "boosters", token])
    File.mkdir_p(booster_dir)

    Enum.each(pack, fn card ->
      filename = get_card_file_name(card)
      image = Card.get_image(card)
      File.write!(Path.join([booster_dir, filename]), image)
    end)

    pack
  end
end
