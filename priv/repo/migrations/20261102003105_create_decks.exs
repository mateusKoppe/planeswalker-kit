defmodule CardDimension.Repo.Migrations.CreateDeckTables do
  use Ecto.Migration

  def change do
    create table(:ygo_decks) do
      add :name, :string, null: false
      add :description, :text, null: true

      add :player_id, references(:players, type: :string, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:ygo_deck_cards) do
      add :amount, :integer, default: 1
      add :type, :string, default: "main"

      add :deck_id, references(:ygo_decks, on_delete: :delete_all),
        null: false

      add :card_model_id, references(:ygo_card_models, type: :string, on_delete: :delete_all),
        null: false

      timestamps()
    end

    create table(:mtg_decks) do
      add :name, :string, null: false
      add :description, :text, null: true

      add :player_id, references(:players, type: :string, on_delete: :delete_all), null: false

      timestamps()
    end

    create table(:mtg_deck_cards) do
      add :amount, :integer, default: 1
      add :type, :string, default: "main"

      add :deck_id, references(:mtg_decks, on_delete: :delete_all),
        null: false

      add :card_model_id, references(:mtg_card_models, type: :string, on_delete: :delete_all),
        null: false

      timestamps()
    end
  end
end
