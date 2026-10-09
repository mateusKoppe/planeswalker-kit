defmodule CardDimensionWeb.CardController do
  import Ecto.Query
  alias CardDimension.{CardRepo, Repo}
  use CardDimensionWeb, :controller

  def card_image(conn, %{"card" => card} = params) do
    size = Map.get(params, "size", "medium")
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    regex = ~r/^(?<set>[A-Z]{3})-(?<collector_number>\d{3}) - (?<name>.+)\.png/i
    card_info = Regex.named_captures(regex, card)
    card_file_name = String.replace(card, "//", "_,,_")
    IO.inspect(card)
    IO.inspect(card_file_name)
    image_path = Path.join([cache_dir, String.downcase(card_info["set"]), "images", card_file_name])

    case Image.open(image_path) do
      {:ok, image} ->
        resized_img =
          case size do
            "tiny" ->
              {:ok, resized_img} = Image.thumbnail(image, 100)
              resized_img

            _ ->
              # {:ok, resized_img} = Image.thumbnail(image, 500)
              image
          end

        {:ok, compressed_binary} =
          Image.write(resized_img, :memory,
            suffix: ".png",
            minimize_file_size: true,
            strip_metadata: true,
            compression: 9
            # palette: true
          )

        conn
        |> put_resp_content_type("image/png")
        |> send_resp(200, compressed_binary)

      {:error, _} ->
        conn
        |> send_resp(404, "Not Found")
    end
  end

  def index(conn, _) do
    query = keyword_query()

    json(conn, query)
  end

  def keyword_query do
    query =
      from w in CardRepo,
        where: w.owner > 0,
        select: w

    Repo.all(query)
  end
end
