defmodule PlaneswalkerkitWeb.BoosterHTML do
  use PlaneswalkerkitWeb, :html

  def index(assigns) do
    ~H"""
      <%= for card <- @pack do %>
        <img width="300" style="display: inline-block" src={"http://localhost:4000/cards/image/#{card}"}/>
      <% end %>
    """
  end

  embed_templates "booster_html/*"
end
