defmodule CardDimensionWeb.BoosterHTML do
  use CardDimensionWeb, :html

  def index(assigns) do
    ~H"""
      <%= for card <- @pack do %>
        <img width="300" style="display: inline-block" src={"/cards/image/#{card}"}/>
      <% end %>
    """
  end

  embed_templates "booster_html/*"
end
