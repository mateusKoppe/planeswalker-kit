defmodule CardDimension.Repo.Migrations.AddYugiohCards do
  use Ecto.Migration

  def change do
    create table(:ygo_products) do
      add :name, :string, null: false
      add :type, :string, null: false
      add :code, :string, null: false
      add :image_url, :text, null: true
      add :released_at, :date, null: true

      timestamps()
    end

    create unique_index(:ygo_products, :code)

    create table(:ygo_card_models, primary_key: false) do
      add :id, :string, primary_key: true
      add :ygo_id, :integer, null: false
      add :name, :string, null: false
      add :product_id, references(:ygo_products, on_delete: :delete_all), null: false
      add :description, :text, default: ""
      add :flavor_text, :text, default: ""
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

    create table(:ygo_cards, primary_key: false) do
      add :id, :string, primary_key: true
      add :player_id, references(:players, type: :string, on_delete: :delete_all), null: false

      add :card_model_id, references(:ygo_card_models, type: :string, on_delete: :delete_all),
        null: false

      add :printed_at, :utc_datetime, null: true
      add :recycled_at, :utc_datetime, null: true

      timestamps()
    end
  end
end
