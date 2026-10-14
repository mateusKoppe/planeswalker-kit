defmodule CardDimensionWeb.CachedImageController do
  use CardDimensionWeb, :controller

  @cache_dir "priv/static/cached"

  def card_image(conn, %{"image" => image}) do
    filename =
      :crypto.hash(:sha256, image)
      |> Base.encode16(case: :lower)

    size = "normal"

    filepath = Path.join([@cache_dir, "#{filename}.png"])

    case Image.open(filepath) do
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
        response = Req.get!(image)
        blob = response.body

        Image.write!(Image.open!(blob), filepath,
          suffix: ".png",
          minimize_file_size: true,
          strip_metadata: true,
          compression: 9
        )

        conn
        |> put_resp_content_type("image/png")
        |> send_resp(200, blob)
    end
  end
end
