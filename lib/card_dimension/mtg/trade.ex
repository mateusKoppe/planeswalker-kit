defmodule CardDimension.Mtg.Trade do
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Mtg.{PlayerCard, TradeCard}
  alias CardDimension.Accounts.Player

  @derive {Jason.Encoder,
           only: [
             :id,
             :description,
             :player_creator_id,
             :player_target_id,
             :player_last_change_id
           ]}
  schema "mtg_trades" do
    field :description
    field :status, Ecto.Enum, values: [:draft, :open, :approved, :cancelled]

    belongs_to :player_creator, Player, type: :string
    belongs_to :player_target, Player, type: :string
    belongs_to :player_last_change, Player, type: :string
    has_many :trade_cards, TradeCard
    many_to_many :player_cards, PlayerCard, join_through: TradeCard

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :description,
      :status,
      :player_creator_id,
      :player_last_change_id,
      :player_target_id
    ])
    |> validate_required([
      :description,
      :player_creator_id,
      :player_last_change_id,
      :player_target_id
    ])
    |> validate_status()
  end

  # TODO: Block changes when approved or cancelled
  def validate_status(changeset) do
    player_changed? = get_change(changeset, :player_last_change_id) != nil

    case get_change(changeset, :status) do
      :approved ->
        if player_changed? do
          changeset
        else
          add_error(changeset, :status, "This player cannot approve again")
        end

      _ ->
        changeset
    end
  end
end
