defmodule CardDimension.Scryfall do
  # alias CardDimension.{}

  @api_url "https://api.scryfall.com/cards/search?"
  @base_headers [
    {"accept", "*/*"},
    {"User-Agent", "MTGExampleApp/1.0"}
  ]

  def get_cards(query) do
    get_cards(query, 1)
  end

  def get_cards(query, page) do
    q =
      Enum.map(query, fn {key, value} -> "#{key}:#{value}" end)
      |> Enum.join(" ")

    url_query = URI.encode_query(%{"q" => q, "page" => page})

    response =
      Req.get!(
        @api_url <> url_query,
        headers: @base_headers
      )

    next_page =
      if response.body["has_more"] do
        get_cards(query, page + 1)
      else
        []
      end

    response.body["data"] ++ next_page
  end

  def get_image(image_uri) do
    Req.get!(
      image_uri,
      headers: @base_headers
    ).body
  end
end
