defmodule CardDimensionWeb.DeckHTML do
  use CardDimensionWeb, :html
  import CardDimensionWeb.Components.CardComponents

  embed_templates "deck_html/*"

  @doc """
  Renders a deck form.

  The form is defined in the template at
  deck_html/deck_form.html.heex
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true
  attr :return_to, :string, default: nil

  def deck_form(assigns)
end
