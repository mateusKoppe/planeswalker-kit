defmodule CardDimension.Mtg.Trade do
  import Ecto.Changeset
  import Ecto.Query
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Mtg.{Trade, Card}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder,
           only: [:id, :description, :player_creator, :player_target, :player_last_change, :cards]}
  schema "mtg_trades" do
    field :description

    belongs_to :player_creator, Player
    belongs_to :player_target, Player
    belongs_to :player_last_change, Player
    many_to_many :cards, Card, join_through: CardDimension.Ygo.TradeCards

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [])
    |> validate_required([])
  end

  def get_trades() do
    from(Trade,
      preload: [:player_creator, :player_target, :player_last_change, cards: :card_model]
    )
    |> Repo.all()
  end
end
