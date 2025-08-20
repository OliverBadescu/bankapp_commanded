defmodule BankingApp.CommandedApplication do
  use Commanded.Application, otp_app: :banking_app

  router BankingApp.Router
end