defmodule CardDimension.Mtg.Card do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Mtg.{CardModel, Card, Trade, TradeCard}
  alias CardDimension.Account.Player

  @derive {Jason.Encoder, only: [:id, :printed_at, :recycled_at, :card_model, :inserted_at ]}
  @primary_key {:id, :string, autogenerate: false}
  schema "mtg_cards" do
    field :printed_at, :date
    field :recycled_at, :date

    belongs_to :card_model, CardModel, type: :string
    belongs_to :player, Player
    many_to_many :trades, Trade, join_through: TradeCard

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :id,
      :printed_at,
      :recycled_at,
      :card_id,
      :player_id
    ])
    |> validate_required([
      :id,
      :card_id,
      :player_id
    ])
    |> unique_constraint([:id])
  end

  def get_collection(player_id) do
    from(card in Card,
      join: model in assoc(card, :card_model),
      join: product in assoc(model, :product),
      where: card.player_id == ^player_id,
      order_by: [product.released_at, model.id],
      group_by: [model.id],
      select: {model, count(card.id)}
    )
    |> Repo.all()
  end
end
