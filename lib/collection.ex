defmodule Collection do
  def get_collection(set) do
    get_collection(set, 1)
  end

  def get_collection(set, page) do
    query = URI.encode_query(%{"q" => "set:#{set} -type:'Basic Land' order:set", "page" => page})

    response =
      Req.get!(
        "https://api.scryfall.com/cards/search?" <> query,
        headers: [
          {"accept", "*/*"},
          {"User-Agent", "MTGExampleApp/1.0"}
        ]
      )

    cards = Enum.map(response.body["data"], &Card.formatCards/1)

    next_page =
      if response.body["has_more"] do
        get_collection(set, page + 1)
      else
        []
      end

    cards ++ next_page
  end
end
