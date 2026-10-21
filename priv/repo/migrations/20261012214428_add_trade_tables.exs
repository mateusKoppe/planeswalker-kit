defmodule CardDimension.Repo.Migrations.AddTradeTables do
  use Ecto.Migration

  def change do
    create table(:ygo_trades) do
      add :description, :text, null: true
      add :player_creator_id, references(:players, on_delete: :delete_all), null: false
      add :player_target_id, references(:players, on_delete: :delete_all), null: false
      add :player_last_change_id, references(:players, on_delete: :delete_all), null: false
      add :status, :string, default: "draft"
      add :closed_at, :date, null: true

      timestamps()
    end

    create table(:ygo_trades_cards, primary_key: false) do
      add :trade_id, references(:ygo_trades, on_delete: :delete_all),
        null: false,
        primary_key: true

      add :card_id, references(:ygo_cards, type: :string, on_delete: :delete_all),
        null: false,
        primary_key: true

      add :from_player, references(:players, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:mtg_trades) do
      add :description, :text, null: true
      add :player_creator_id, references(:players, on_delete: :delete_all), null: false
      add :player_target_id, references(:players, on_delete: :delete_all), null: false
      add :player_last_change_id, references(:players, on_delete: :delete_all), null: false
      add :status, :string, default: "draft"
      add :closed_at, :date, null: true

      timestamps()
    end

    create table(:mtg_trades_cards, primary_key: false) do
      add :trade_id, references(:mtg_trades, on_delete: :delete_all),
        null: false,
        primary_key: true

      add :card_id, references(:mtg_cards, type: :string, on_delete: :delete_all),
        null: false,
        primary_key: true

      add :from_player, references(:players, on_delete: :delete_all), null: false

      timestamps()
    end
  end
end
