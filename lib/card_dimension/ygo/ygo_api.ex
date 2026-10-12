defmodule CardDimension.Ygo.YgoApi do
  @api_url "https://db.ygoprodeck.com/api/v7"

  ## There is no filtering in the endpoint
  def get_sets_info() do
    Req.new(base_url: @api_url, url: "/cardsets.php")
    |> Req.get()
  end

  def get_set_cards(name) do
    Req.new(base_url: @api_url, url: "/cardinfo.php", params: [cardset: name])
    |> Req.get()
  end
end
