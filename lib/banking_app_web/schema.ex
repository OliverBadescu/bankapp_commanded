defmodule BankingAppWeb.Schema do
  use Absinthe.Schema

  alias BankingAppWeb.Resolvers

  object :account do
    field :account_id, :string
    field :account_holder, :string
    field :balance, :integer
    field :status, :string
  end

  input_object :open_account_input do
    field :account_id, non_null(:string)
    field :account_holder, non_null(:string)
    field :initial_balance, :integer, default_value: 0
  end

  input_object :deposit_money_input do
    field :account_id, non_null(:string)
    field :amount, non_null(:integer)
  end

  input_object :withdraw_money_input do
    field :account_id, non_null(:string)
    field :amount, non_null(:integer)
  end

  input_object :transfer_money_input do
    field :from_account_id, non_null(:string)
    field :to_account_id, non_null(:string)
    field :amount, non_null(:integer)
  end

  query do
    field :account, :account do
      arg :account_id, non_null(:string)
      resolve &Resolvers.Accounts.get_account/3
    end

    field :accounts, list_of(:account) do
      resolve &Resolvers.Accounts.list_accounts/3
    end
  end

  mutation do
    field :open_account, :account do
      arg :input, non_null(:open_account_input)
      resolve &Resolvers.Accounts.open_account/3
    end

    field :deposit_money, :account do
      arg :input, non_null(:deposit_money_input)
      resolve &Resolvers.Accounts.deposit_money/3
    end

    field :withdraw_money, :account do
      arg :input, non_null(:withdraw_money_input)
      resolve &Resolvers.Accounts.withdraw_money/3
    end

    field :transfer_money, :boolean do
      arg :input, non_null(:transfer_money_input)
      resolve &Resolvers.Accounts.transfer_money/3
    end
  end
end