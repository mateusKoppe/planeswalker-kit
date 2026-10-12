defmodule CardDimension.Mtg.MtgApi do
  @api_url "https://api.scryfall.com"
  @base_headers [
    {"accept", "*/*"},
    {"User-Agent", "MTGExampleApp/1.0"}
  ]

  def get_set_info(set) do
    Req.new(
      base_url: @api_url,
      url: "/sets/" <> set,
      headers: @base_headers
    )
    |> Req.get()
  end

  def get_cards(query) do
    get_cards(query, 1)
  end

  def get_cards(query, page) do
    q =
      Enum.map(query, fn {key, value} -> "#{key}:#{value}" end)
      |> Enum.join(" ")

    response =
      Req.new(
        base_url: @api_url,
        url: "/cards/search",
        params: [q: q, page: page],
        headers: @base_headers
      )
      |> Req.get!()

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
