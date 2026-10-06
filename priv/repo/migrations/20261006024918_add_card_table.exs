defmodule CardDimension.Repo.Migrations.AddCardTable do
  use Ecto.Migration

  def change do
    create table("mtg_cards") do
      add :name, :string, null: false
      add :set, :string, null: false
      add :collect_number, :integer, null: false
      add :type_line, :string, null: false
      add :image_url, :text, null: false
      add :mana_cost, :string, null: false
      add :oracle_text, :text, null: false
      add :flavor_text, :text, null: false
      add :rarity, :integer, default: 0, null: false
      add :artist, :string, null: true
      add :power, :string, null: true
      add :toughness, :string, null: true
      add :frame, :string, null: true
      # rarity going to be used as enum
      add :colors, :string, null: false
      add :colors_identity, :string, null: false
      add :keywords, :string, null: true

      timestamps()
    end
  end
end
