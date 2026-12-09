defmodule CardDimensionWeb.Components.CardComponents do
  use CardDimensionWeb, :html

  def card_image_src(%CardDimension.Mtg.Card{id: id}) do
    "/images/cache/mtg/#{id}.png"
  end

  def card_image_src(%CardDimension.Ygo.Card{ygo_id: ygo_id}) do
    "/images/cache/ygo/#{ygo_id}.jpg"
  end

  def card_link(%{card: card, game: game, player: player}) do
    "/#{game.code()}/#{if player, do: "players/#{player.id}/"}cards/#{card.id}"
  end

  def card_trade_link(%CardDimension.Mtg.PlayerCard{}, trade) do
    ~p"/mtg/trades/#{trade.id}"
  end

  def card_trade_link(%CardDimension.Ygo.PlayerCard{}, trade) do
    ~p"/ygo/trades/#{trade.id}"
  end

  def format_date(date) do
    "#{Integer.to_string(date.day) |> String.pad_leading(2, "0")}/#{Integer.to_string(date.month) |> String.pad_leading(2, "0")}/#{date.year}"
  end

  attr :game, :map, default: nil
  attr :action, :map, default: nil
  attr :player, :integer, default: nil
  attr :cards, :map, default: nil
  def card_list(assigns) do
    ~H"""
    <div class="card-list">
      <%= for {card, amount} <- @cards do %>
        <a href={card_link(%{card: card, player: @player, game: @game})}>
          <figure class="card">
            <div class="info">
              <span class="amount"><small>x</small>{amount}</span>
            </div>
            <input
              :if={@action["type"] in ["add-to-deck"]}
              name={"cards[#{card.id}]"}
              type="checkbox"
            />
            <img alt={card.name} src={card_image_src(card)} loading="lazy" />
          </figure>
        </a>
      <% end %>
    </div>
    """
  end

  def card_history(assigns) do
    card = assigns.card

    history =
      [
        {card.inserted_at, "Adicionada na dimensão."}
        | if(card.printed_at, do: [{card.printed_at, "Marcada como impressa."}], else: [])
      ]
      |> Enum.concat(
        Enum.map(card.trades, fn trade ->
          assigns = %{trade: trade, card: card}
          {trade.updated_at,
           ~H"Trocada em <a href={card_trade_link(@card, @trade)}>{@trade.description}</a>"}
        end)
      )
      |> Enum.sort(fn {date_a, _}, {date_b, _} -> Date.after?(date_a, date_b) end)

    assigns = assign(assigns, :history, history)

    ~H"""
    <ul class="card-history">
      <li :for={{date, description} <- @history}>
        <small><font style="font-family: Arial">{format_date(date)}</font> - {description}</small>
      </li>
    </ul>
    """
  end
end
