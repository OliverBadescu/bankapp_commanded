defmodule BankingApp.Accounts.Events.MoneyWithdrawn do
  @derive Jason.Encoder
  defstruct [:account_id, :amount, :balance]
end