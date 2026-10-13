defmodule CardDimension.Ygo.YgoCollection do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{YgoCard, YgoCollection}
  alias CardDimension.Account.Player

  @derive {Jason.Encoder, only: [:id]}
  @primary_key {:id, :string, autogenerate: false}
  schema "players_ygo_cards" do
    # field :id, :string
    field :printed, :boolean, default: false

    belongs_to :ygo_card, YgoCard
    belongs_to :player, Player

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :id,
      :printed,
      :ygo_card_id,
      :player_id
    ])
    |> validate_required([
      :id,
      :ygo_card_id,
      :player_id
    ])
    |> unique_constraint([:id])
  end

  def get_collection(player_id) do
    from(yc in YgoCollection,
      join: card in assoc(yc, :ygo_card),
      join: product in assoc(card, :ygo_product),
      where: yc.player_id == ^player_id,
      order_by: [product.released_at, card.set_code],
      select: card
    )
    |> Repo.all()

    # from(yc in YgoCollection,
    #   join: card in assoc(yc, :ygo_card),
    #   where: yc.player_id == ^player_id,
    #   select: card
    # ) |> Repo.all()
  end
end
