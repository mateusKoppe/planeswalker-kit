defmodule PlaneswalkerkitWeb.CardController do
  use PlaneswalkerkitWeb, :controller

  def card_image(conn, %{"card" => card}) do
    cache_dir = Application.get_env(:planeswalkerkit, Planeswalkerkit)[:cache_folder]
    regex = ~r/^(?<set>[A-Z]{3})-(?<collector_number>\d{3}) - (?<name>.+)\.png/i
    card_info = Regex.named_captures(regex, card)
    image_path = Path.join([cache_dir, String.downcase(card_info["set"]), "images", card])
    case File.read(image_path) do
      {:ok, image} ->
        conn
        |> put_resp_content_type("image/png")
        |> send_resp(200, image)

      {:error, _} -> 
        conn
        |> send_resp(404, "Not Found")
    end
  end
end
