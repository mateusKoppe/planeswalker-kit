defmodule CardDimension.Repo.Migrations.AddTradeTables do
  use Ecto.Migration

  def change do
    create table(:ygo_trades) do
      add :description, :text, null: true
      add :player_creator_id, references(:players, on_delete: :delete_all), null: false
      add :player_target_id, references(:players, on_delete: :delete_all), null: false
      add :player_last_change, references(:players, on_delete: :delete_all), null: false
      add :status, :string, default: "open"
      add :closed_at, :date, null: true

      timestamps()
    end

    create table(:ygo_trades_cards) do
      add :description, :text, null: false
      add :ygo_trade_id, references(:ygo_trades, on_delete: :delete_all), null: false
      add :ygo_card_id, references(:ygo_cards, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:mtg_trades) do
      add :description, :text, null: true
      add :player_creator_id, references(:players, on_delete: :delete_all), null: false
      add :player_target_id, references(:players, on_delete: :delete_all), null: false
      add :player_last_change, references(:players, on_delete: :delete_all), null: false
      add :status, :string, default: "open"
      add :closed_at, :date, null: true

      timestamps()
    end

    create table(:mtg_trades_cards) do
      add :description, :text, null: false
      add :mtg_trade_id, references(:mtg_trades, on_delete: :delete_all), null: false
      add :mtg_card_id, references(:mtg_cards, on_delete: :delete_all), null: false

      timestamps()
    end
  end
end
