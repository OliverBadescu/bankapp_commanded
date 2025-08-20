defmodule BankingApp.Accounts.Commands.WithdrawMoney do
  @derive Jason.Encoder
  defstruct [:account_id, :amount]

  def new(account_id, amount) do
    %__MODULE__{
      account_id: account_id,
      amount: amount
    }
  end
end