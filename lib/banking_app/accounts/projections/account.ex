defmodule BankingApp.Accounts.Projections.Account do
  use Ecto.Schema
  alias BankingApp.Repo

  @primary_key {:account_id, :string, []}
  schema "accounts_projection" do
    field :account_holder, :string
    field :balance, :integer, default: 0
    field :status, :string, default: "active"

    timestamps(type: :utc_datetime_usec)
  end

  def get_by_account_id(account_id) do
    Repo.get(__MODULE__, account_id)
  end

  def list_all do
    Repo.all(__MODULE__)
  end

  def create(attrs) do
    %__MODULE__{}
    |> change(attrs)
    |> Repo.insert()
  end

  def update(account, attrs) do
    account
    |> change(attrs)
    |> Repo.update()
  end

  defp change(account, attrs) do
    import Ecto.Changeset

    account
    |> cast(attrs, [:account_id, :account_holder, :balance, :status])
    |> validate_required([:account_id, :account_holder])
    |> validate_number(:balance, greater_than_or_equal_to: 0)
  end
end
