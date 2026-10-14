defmodule CardDimension.Ygo.Card do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{CardModel, Card}
  alias CardDimension.Account.Player

  @derive {Jason.Encoder, only: [:id, :card_model, :player]}
  @primary_key {:id, :string, autogenerate: false}
  schema "ygo_cards" do
    field :printed_at, :date
    field :recycled_at, :date

    belongs_to :card_model, CardModel
    belongs_to :player, Player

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
      order_by: [product.released_at, model.set_code],
      select: model
    )
    |> Repo.all()

    # from(yc in YgoCollection,
    #   join: card in assoc(yc, :ygo_card),
    #   where: yc.player_id == ^player_id,
    #   select: card
    # ) |> Repo.all()
  end
end
