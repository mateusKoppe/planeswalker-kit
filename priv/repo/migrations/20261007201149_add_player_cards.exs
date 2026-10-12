defmodule CardDimension.Repo.Migrations.AddPlayerCards do
  use Ecto.Migration

  def change do
    create table(:players_mtg_cards, primary_key: false) do
      add :id, :string, primary_key: true
      add :player_id, references(:players, on_delete: :delete_all), null: false
      add :mtg_card_id, references(:mtg_cards, on_delete: :delete_all), null: false
      add :printed, :boolean, default: false

      timestamps()
    end
  end
end
