defmodule BankingApp.Accounts.Commands.TransferMoney do
  @derive Jason.Encoder
  defstruct [:from_account_id, :to_account_id, :amount]

  def new(from_account_id, to_account_id, amount) do
    %__MODULE__{
      from_account_id: from_account_id,
      to_account_id: to_account_id,
      amount: amount
    }
  end
end