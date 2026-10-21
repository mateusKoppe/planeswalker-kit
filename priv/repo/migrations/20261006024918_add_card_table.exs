defmodule CardDimension.Repo.Migrations.AddCardTable do
  use Ecto.Migration

  def change do
    create table(:mtg_products) do
      add :code, :string, null: false
      add :name, :string, null: true
      add :type, :string, default: "expansion"
      add :block, :string, null: true
      add :image_url, :text, null: true
      add :released_at, :date, null: true

      timestamps()
    end

    create table(:mtg_card_models, primary_key: false) do
      add :id, :string, primary_key: true
      add :name, :string, null: false
      add :product_id, references(:mtg_products, on_delete: :delete_all), null: false
      add :typeline, :string, null: false
      add :image_url, :text, null: false
      add :mana_cost, :string, default: ""
      add :description, :text, default: ""
      add :flavor_text, :text, null: true
      add :rarity, :integer, null: false
      add :artist, :string, null: true
      add :power, :string, null: true
      add :toughness, :string, null: true
      add :frame, :string, null: true
      add :colors, :map, default: "[]"
      add :color_identity, :map, default: "[]"
      add :keywords, :map, default: "[]"

      timestamps()
    end
  end
end
