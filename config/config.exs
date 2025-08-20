# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :banking_app,
  ecto_repos: [BankingApp.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configures the endpoint
config :banking_app, BankingAppWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: BankingAppWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: BankingApp.PubSub,
  live_view: [signing_salt: "EaZF+Qid"]

# Configures the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :banking_app, BankingApp.Mailer, adapter: Swoosh.Adapters.Local

# Configures Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Configure Commanded
config :banking_app, BankingApp.CommandedApplication,
  event_store: [
    adapter: Commanded.EventStore.Adapters.EventStore,
    event_store: BankingApp.EventStore
  ],
  pubsub: :local,
  registry: :local

config :banking_app, event_stores: [BankingApp.EventStore]

config :eventstore, BankingApp.EventStore,
  serializer: Commanded.Serialization.JsonSerializer

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
