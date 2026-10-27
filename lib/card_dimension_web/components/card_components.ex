defmodule CardDimensionWeb.Components.CardComponents do
  use CardDimensionWeb, :html

  def card_image_src(%CardDimension.Mtg.CardModel{id: id}) do
    "/images/cache/mtg/#{id}.png"
  end

  def card_image_src(%CardDimension.Ygo.CardModel{ygo_id: ygo_id}) do
    "/images/cache/ygo/#{ygo_id}.jpg"
  end

  def card_link(%{card: card, game: game, player: player}) do
    "/#{game.code}/#{if player, do: "players/#{player.id}/"}cards/#{card.id}"
  end

  attr :player, :integer, default: nil

  def card_list(assigns) do
    ~H"""
    <div class="card-list">
      <%= for {card, amount} <- @cards do %>
        <%!-- <a href={"/#{@game.code}/players/#{@from_player.id}/cards/#{card.id}"}> --%>
        <a href={card_link(%{card: card, player: @player, game: @game})}>
          <figure class="card">
            <img alt={card.name} src={card_image_src(card)} loading="lazy" />
            <span class="amount">{amount}</span>
          </figure>
        </a>
      <% end %>
    </div>
    """
  end
end
