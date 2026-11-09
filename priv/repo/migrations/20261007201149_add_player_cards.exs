defmodule CardDimension.Repo.Migrations.AddPlayerCards do
  use Ecto.Migration

  def change do
    create table(:mtg_cards, primary_key: false) do
      add :id, :string, primary_key: true
      add :player_id, references(:players, type: :string, on_delete: :delete_all), null: false

      add :card_model_id, references(:mtg_card_models, type: :string, on_delete: :delete_all),
        null: false

      add :printed_at, :utc_datetime, null: true
      add :recycled_at, :utc_datetime, null: true

      timestamps()
    end
  end
end
