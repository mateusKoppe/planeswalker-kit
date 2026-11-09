defmodule CardDimension.Repo.Migrations.CreatePlayersAuthTables do
  use Ecto.Migration

  def change do
    create table(:players, primary_key: false) do
      add :id, :string, primary_key: true
      add :nickname, :string, null: false, size: 160
      add :hashed_password, :string
      add :confirmed_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create table(:players_tokens) do
      add :player_id, references(:players, type: :string, on_delete: :delete_all), null: false
      add :token, :binary, null: false, size: 32
      add :context, :string, null: false
      add :sent_to, :string
      add :authenticated_at, :utc_datetime

      timestamps(type: :utc_datetime, updated_at: false)
    end

    # create index(:players_tokens, [:player_id])
    # create unique_index(:players_tokens, [:context, :token])
  end
end
