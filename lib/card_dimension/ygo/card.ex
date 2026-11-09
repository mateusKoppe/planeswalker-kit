defmodule CardDimension.Ygo.Card do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{CardModel, Card, TradeCard, Trade}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder, only: [:id, :card_model, :player]}
  @primary_key {:id, :string, autogenerate: false}
  schema "ygo_cards" do
    field :printed_at, :utc_datetime
    field :recycled_at, :utc_datetime

    belongs_to :card_model, CardModel, type: :string
    belongs_to :player, Player, type: :string
    many_to_many :trades, Trade, join_through: TradeCard

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :id,
      :printed_at,
      :recycled_at,
      :card_model_id,
      :player_id
    ])
    |> validate_required([
      :id,
      :card_model_id,
      :player_id
    ])
    |> unique_constraint([:id])
  end

  def get_collection(player_id) do
    from(card in Card,
      join: model in assoc(card, :card_model),
      join: product in assoc(model, :product),
      where: card.player_id == ^player_id,
      order_by: [desc: product.released_at, asc: model.id],
      group_by: [model.id],
      select: {model, count(card.id)}
    )
    |> Repo.all()
  end
end
