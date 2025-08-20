defmodule BankingApp.Repo.Migrations.CreateAccountsProjection do
  use Ecto.Migration

  def change do
    create table(:accounts_projection, primary_key: false) do
      add :account_id, :string, primary_key: true
      add :account_holder, :string, null: false
      add :balance, :integer, default: 0
      add :status, :string, default: "active"
      
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:accounts_projection, [:account_id])
  end
end
