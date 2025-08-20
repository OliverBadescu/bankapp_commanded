defmodule BankingApp.Accounts.Aggregates.Account do
  @derive Jason.Encoder
  defstruct [:account_id, :account_holder, :balance, :status]

  alias BankingApp.Accounts.Commands.{
    OpenAccount,
    DepositMoney,
    WithdrawMoney,
    TransferMoney
  }

  alias BankingApp.Accounts.Events.{
    AccountOpened,
    MoneyDeposited,
    MoneyWithdrawn,
    MoneyTransferred
  }

  def execute(%__MODULE__{account_id: nil}, %OpenAccount{} = command) do
    %{account_id: account_id, account_holder: account_holder, initial_balance: initial_balance} = command

    cond do
      is_nil(account_id) or account_id == "" ->
        {:error, :account_id_required}

      is_nil(account_holder) or account_holder == "" ->
        {:error, :account_holder_required}

      initial_balance < 0 ->
        {:error, :initial_balance_must_not_be_negative}

      true ->
        %AccountOpened{
          account_id: account_id,
          account_holder: account_holder,
          initial_balance: initial_balance
        }
    end
  end

  def execute(%__MODULE__{status: :closed}, _command) do
    {:error, :account_closed}
  end

  def execute(%__MODULE__{account_id: nil}, _command) do
    {:error, :account_not_opened}
  end

  def execute(%__MODULE__{} = _account, %DepositMoney{amount: amount}) when amount <= 0 do
    {:error, :amount_must_be_positive}
  end

  def execute(%__MODULE__{account_id: account_id, balance: balance}, %DepositMoney{amount: amount}) do
    %MoneyDeposited{
      account_id: account_id,
      amount: amount,
      balance: balance + amount
    }
  end

  def execute(%__MODULE__{balance: _balance}, %WithdrawMoney{amount: amount}) when amount <= 0 do
    {:error, :amount_must_be_positive}
  end

  def execute(%__MODULE__{balance: balance}, %WithdrawMoney{amount: amount}) when balance < amount do
    {:error, :insufficient_funds}
  end

  def execute(%__MODULE__{account_id: account_id, balance: balance}, %WithdrawMoney{amount: amount}) do
    %MoneyWithdrawn{
      account_id: account_id,
      amount: amount,
      balance: balance - amount
    }
  end

  def execute(%__MODULE__{balance: _balance}, %TransferMoney{amount: amount}) when amount <= 0 do
    {:error, :amount_must_be_positive}
  end

  def execute(%__MODULE__{balance: balance}, %TransferMoney{amount: amount}) when balance < amount do
    {:error, :insufficient_funds}
  end

  def execute(%__MODULE__{account_id: from_account_id}, %TransferMoney{
        from_account_id: from_account_id,
        to_account_id: to_account_id,
        amount: amount
      }) do
    %MoneyTransferred{
      from_account_id: from_account_id,
      to_account_id: to_account_id,
      amount: amount
    }
  end


  def apply(%__MODULE__{} = _account, %AccountOpened{} = event) do
    %__MODULE__{
      account_id: event.account_id,
      account_holder: event.account_holder,
      balance: event.initial_balance,
      status: :active
    }
  end

  def apply(%__MODULE__{} = account, %MoneyDeposited{} = event) do
    %__MODULE__{account | balance: event.balance}
  end

  def apply(%__MODULE__{} = account, %MoneyWithdrawn{} = event) do
    %__MODULE__{account | balance: event.balance}
  end

  def apply(%__MODULE__{} = account, %MoneyTransferred{amount: amount}) do
    %__MODULE__{account | balance: account.balance - amount}
  end
end
