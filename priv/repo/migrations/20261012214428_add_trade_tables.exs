defmodule CardDimension.Repo.Migrations.AddTradeTables do
  use Ecto.Migration

  def change do
    create table(:ygo_trades) do
      add :description, :text, null: true
      add :status, :string, default: "draft"
      add :closed_at, :date, null: true

      add :player_creator_id, references(:players, type: :string, on_delete: :delete_all), null: false
      add :player_target_id, references(:players, type: :string, on_delete: :delete_all), null: false
      add :player_last_change_id, references(:players, type: :string, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:ygo_trade_cards) do
      add :trade_id, references(:ygo_trades, on_delete: :delete_all),
        null: false

      add :player_card_id, references(:player_ygo_cards, type: :string, on_delete: :delete_all),
        null: false

      add :from_player_id, references(:players, type: :string, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:mtg_trades) do
      add :description, :text, null: true
      add :status, :string, default: "draft"
      add :closed_at, :date, null: true

      add :player_creator_id, references(:players, type: :string, on_delete: :delete_all), null: false
      add :player_target_id, references(:players, type: :string, on_delete: :delete_all), null: false
      add :player_last_change_id, references(:players, type: :string, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:mtg_trade_cards) do
      add :trade_id, references(:mtg_trades, on_delete: :delete_all),
        null: false

      add :player_card_id, references(:player_mtg_cards, type: :string, on_delete: :delete_all),
        null: false

      add :from_player_id, references(:players, type: :string, on_delete: :delete_all), null: false

      timestamps()
    end
  end
end
