defmodule CardDimension.Repo.Migrations.AddYugiohCards do
  use Ecto.Migration

  def change do
    create table(:ygo_products) do
      add :name, :string, null: false
      add :type, :integer, null: false
      add :code, :string, null: false
      add :image_url, :text, null: false
      add :released_at, :date, null: true

      timestamps()
    end

    create table(:ygo_cards) do
      add :ygo_id, :integer, null: false
      add :name, :string, null: false
      add :ygo_product_id, references(:ygo_products, on_delete: :delete_all), null: false
      add :set_code, :string, null: false
      add :description, :text, null: false
      add :image_url, :text, null: false
      add :typeline, :map, default: "[]"
      add :type, :string, null: false
      add :race, :string, default: "Normal"
      add :frame_type, :string, null: false
      add :atk, :integer, null: true
      add :def, :integer, null: true
      add :level, :integer, null: true
      add :attribute, :string, null: true

      timestamps()
    end
  end
end
