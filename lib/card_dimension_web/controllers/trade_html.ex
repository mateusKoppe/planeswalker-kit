defmodule CardDimensionWeb.TradeHTML do
  use CardDimensionWeb, :html

  import CardDimensionWeb.Components.CardComponents
  embed_templates "trade_html/*"

  @doc """
  Renders a trade form.

  The form is defined in the template at
  trade_html/trade_form.html.heex
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true
  attr :return_to, :string, default: nil

  def trade_form(assigns)
end
