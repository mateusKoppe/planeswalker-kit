# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :card_dimension, :scopes,
  player: [
    default: true,
    module: CardDimension.Accounts.Scope,
    assign_key: :current_scope,
    access_path: [:player, :id],
    schema_key: :player_id,
    schema_type: :id,
    schema_table: :players,
    test_data_fixture: CardDimension.AccountsFixtures,
    test_setup_helper: :register_and_log_in_player
  ]

config :card_dimension,
  ecto_repos: [CardDimension.Repo],
  generators: [timestamp_type: :utc_datetime]

config :card_dimension, CardDimension,
  cards_dir: System.get_env("CARDS_DIR"),
  cache_dir:
    System.get_env("CACHE_DIR") || Path.join([System.get_env("HOME"), ".cache", "card_dimension"]),
  db_dir: System.get_env("DB_DIR") || Path.join([System.get_env("CARDS_DIR"), ".db"])

# Configure the endpoint
config :card_dimension, CardDimensionWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: CardDimensionWeb.ErrorHTML, json: CardDimensionWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: CardDimension.PubSub,
  live_view: [signing_salt: "om+5fx4B"]

config :card_dimension, CardDimension.BoosterPackToken,
  secret_key: System.get_env("BOOSTER_PACK_SECRET_KEY") || "booster_pack_secret_key"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :card_dimension, CardDimension.Mailer, adapter: Swoosh.Adapters.Local

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  card_dimension: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
