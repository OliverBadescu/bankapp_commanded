defmodule BankingAppWeb.Resolvers.Accounts do
  alias BankingApp.Accounts.Projections.Account, as: AccountProjection

  def open_account(_parent, %{input: input}, _resolution) do
    # For demo purposes, create account directly in the database
    attrs = %{
      account_id: input.account_id,
      account_holder: input.account_holder,
      balance: input.initial_balance || 0,
      status: "active"
    }
    
    case AccountProjection.create(attrs) do
      {:ok, account} ->
        {:ok, %{
          account_id: account.account_id,
          account_holder: account.account_holder,
          balance: account.balance,
          status: account.status
        }}
      
      {:error, changeset} ->
        {:error, "Failed to create account: #{inspect(changeset.errors)}"}
    end
  end

  def deposit_money(_parent, %{input: input}, _resolution) do
    case AccountProjection.get_by_account_id(input.account_id) do
      nil -> 
        {:error, "Account not found"}
      account ->
        new_balance = account.balance + input.amount
        case AccountProjection.update(account, %{balance: new_balance}) do
          {:ok, updated_account} ->
            {:ok, %{
              account_id: updated_account.account_id,
              account_holder: updated_account.account_holder,
              balance: updated_account.balance,
              status: updated_account.status
            }}
          {:error, changeset} ->
            {:error, "Failed to deposit: #{inspect(changeset.errors)}"}
        end
    end
  end

  def withdraw_money(_parent, %{input: input}, _resolution) do
    case AccountProjection.get_by_account_id(input.account_id) do
      nil -> 
        {:error, "Account not found"}
      account ->
        if account.balance < input.amount do
          {:error, "Insufficient funds"}
        else
          new_balance = account.balance - input.amount
          case AccountProjection.update(account, %{balance: new_balance}) do
            {:ok, updated_account} ->
              {:ok, %{
                account_id: updated_account.account_id,
                account_holder: updated_account.account_holder,
                balance: updated_account.balance,
                status: updated_account.status
              }}
            {:error, changeset} ->
              {:error, "Failed to withdraw: #{inspect(changeset.errors)}"}
          end
        end
    end
  end

  def transfer_money(_parent, %{input: input}, _resolution) do
    from_account = AccountProjection.get_by_account_id(input.from_account_id)
    to_account = AccountProjection.get_by_account_id(input.to_account_id)
    
    cond do
      is_nil(from_account) -> {:error, "From account not found"}
      is_nil(to_account) -> {:error, "To account not found"}
      from_account.balance < input.amount -> {:error, "Insufficient funds"}
      true ->
        # Simple transfer without transaction for demo
        {:ok, _} = AccountProjection.update(from_account, %{balance: from_account.balance - input.amount})
        {:ok, _} = AccountProjection.update(to_account, %{balance: to_account.balance + input.amount})
        {:ok, true}
    end
  end

  def get_account(_parent, %{account_id: account_id}, _resolution) do
    case AccountProjection.get_by_account_id(account_id) do
      nil -> {:error, "Account not found"}
      account -> {:ok, %{
        account_id: account.account_id,
        account_holder: account.account_holder,
        balance: account.balance,
        status: account.status
      }}
    end
  end

  def list_accounts(_parent, _args, _resolution) do
    accounts = AccountProjection.list_all()
    |> Enum.map(fn account ->
      %{
        account_id: account.account_id,
        account_holder: account.account_holder,
        balance: account.balance,
        status: account.status
      }
    end)
    {:ok, accounts}
  end

end