defmodule BankingApp.Accounts.Events.MoneyDeposited do
  @derive Jason.Encoder
  defstruct [:account_id, :amount, :balance]
end