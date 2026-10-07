defmodule CardDimension.Repo.Migrations.AddPlayerCards do
  use Ecto.Migration

  def change do
    create table(:players_mtg_cards) do
      add :player_id, references(:players, on_delete: :delete_all), null: false
      add :mtg_card_id, references(:mtg_cards, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime, updated_at: false)
    end
  end
end
