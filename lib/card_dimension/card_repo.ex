defmodule CardDimension.CardRepo do
  use Ecto.Schema

  @derive {Jason.Encoder, only: [:id, :name, :owner]}
  schema "cards" do
    field :name
    field :owner, :integer
  end
end
