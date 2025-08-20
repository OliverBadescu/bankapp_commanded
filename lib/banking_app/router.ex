defmodule BankingApp.Router do
  use Commanded.Commands.Router

  alias BankingApp.Accounts.Commands.{
    OpenAccount,
    DepositMoney,
    WithdrawMoney,
    TransferMoney
  }

  alias BankingApp.Accounts.Aggregates.Account

  identify Account, by: :account_id

  dispatch [OpenAccount, DepositMoney, WithdrawMoney], to: Account
  dispatch TransferMoney, to: Account, identity: :from_account_id
end