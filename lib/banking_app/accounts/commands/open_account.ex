defmodule BankingApp.Accounts.Commands.OpenAccount do
  @derive Jason.Encoder
  defstruct [:account_id, :account_holder, :initial_balance]

  def new(account_id, account_holder, initial_balance \\ 0) do
    %__MODULE__{
      account_id: account_id,
      account_holder: account_holder,
      initial_balance: initial_balance
    }
  end
end