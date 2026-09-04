defmodule Collection do
  def generate_card_local_id() do
    pool = Enum.concat([?A..?Z, ?0..?9])

    1..4
    |> Enum.map(fn _ -> Enum.random(pool) end)
    |> List.to_string()
  end

  def get_card_file_name(%{"set" => set, "collector_number" => collector_number, "name" => name}) do
    id = generate_card_local_id()
    "#{String.upcase(set)}-#{String.pad_leading(collector_number, 3, "0")} - #{name} (#{id}).png"
  end

  ## TODO: Handle errors
  def download_images(image_bucket) do
    Enum.each(image_bucket, fn {image_uri, files} ->
      image_blob = Scryfall.get_image(image_uri)

      Enum.each(files, fn file ->
        File.write!(file, image_blob)
        IO.puts("#{file} saved")
      end)
    end)
  end

  def save_cards(cards, folder) do
    to_download =
      Enum.map(cards, &{&1["image_uri"], "#{folder}/#{Collection.get_card_file_name(&1)}"})
      |> Enum.group_by(fn {key, _} -> key end, fn {_, value} -> value end)

    download_images(to_download)
  end
end
