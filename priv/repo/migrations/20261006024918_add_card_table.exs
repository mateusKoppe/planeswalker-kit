defmodule CardDimension.Repo.Migrations.AddCardTable do
  use Ecto.Migration

  def change do
    create table(:mtg_cards) do
      add :set, :string, null: false
      add :set_name, :string, null: true
      add :number, :integer, null: false
      add :name, :string, null: false
      add :type_line, :string, null: false
      add :image_url, :text, null: false
      add :mana_cost, :string, null: false
      add :oracle_text, :text, null: false
      add :flavor_text, :text, null: true
      add :rarity, :integer, null: false
      add :artist, :string, null: true
      add :power, :string, null: true
      add :toughness, :string, null: true
      add :frame, :string, null: true
      # rarity going to be used as enum
      add :colors, :map, default: "[]"
      add :color_identity, :map, default: "[]"
      add :keywords, :map, default: "[]"

      timestamps()
    end

    create unique_index(:mtg_cards, [:set, :number])
  end
end
