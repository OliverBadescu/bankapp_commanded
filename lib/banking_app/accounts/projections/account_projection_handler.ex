defmodule BankingApp.Accounts.Projections.AccountProjectionHandler do
  use Commanded.Projections.Ecto,
    application: BankingApp.CommandedApplication,
    repo: BankingApp.Repo,
    name: "account_projection"

  alias BankingApp.Accounts.Events.{
    AccountOpened,
    MoneyDeposited,
    MoneyWithdrawn,
    MoneyTransferred
  }

  alias BankingApp.Accounts.Projections.Account

  project %AccountOpened{} = event, _metadata, fn multi ->
    Ecto.Multi.insert(multi, :account_projection, %Account{
      account_id: event.account_id,
      account_holder: event.account_holder,
      balance: event.initial_balance,
      status: "active"
    })
  end

  project %MoneyDeposited{} = event, _metadata, fn multi ->
    account = Account.get_by_account_id(event.account_id)

    Ecto.Multi.update(multi, :account_projection,
      Ecto.Changeset.change(account, balance: event.balance)
    )
  end

  project %MoneyWithdrawn{} = event, _metadata, fn multi ->
    account = Account.get_by_account_id(event.account_id)

    Ecto.Multi.update(multi, :account_projection,
      Ecto.Changeset.change(account, balance: event.balance)
    )
  end

  project %MoneyTransferred{} = event, _metadata, fn multi ->
    from_account = Account.get_by_account_id(event.from_account_id)
    to_account = Account.get_by_account_id(event.to_account_id)

    multi
    |> Ecto.Multi.update(:from_account,
        Ecto.Changeset.change(from_account, balance: from_account.balance - event.amount)
       )
    |> Ecto.Multi.update(:to_account,
        Ecto.Changeset.change(to_account, balance: to_account.balance + event.amount)
       )
  end
end
