defmodule CardDimension.Repo.Migrations.AddPlayerCards do
  use Ecto.Migration

  def change do
    @primary_key {:id, :string, autogenerate: false}
    create table(:mtg_cards) do
      add :player_id, references(:players, on_delete: :delete_all), null: false

      add :card_model_id, references(:mtg_card_models, type: :string, on_delete: :delete_all),
        null: false

      add :printed_at, :date, null: true
      add :recycled_at, :date, null: true

      timestamps()
    end
  end
end
