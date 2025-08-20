defmodule BankingApp.Accounts.Events.AccountOpened do
  @derive Jason.Encoder
  defstruct [:account_id, :account_holder, :initial_balance]
end