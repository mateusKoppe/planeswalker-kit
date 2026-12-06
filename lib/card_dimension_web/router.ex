defmodule CardDimensionWeb.Router do
  use CardDimensionWeb, :router
  # alias CardDimensionWeb.Ygo.YgoCollectionController

  import CardDimensionWeb.PlayerAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CardDimensionWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_player
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  def assign_game(conn, game) do
    conn
    |> assign(
      :game,
      case game do
        :mtg -> CardDimension.Mtg
        :ygo -> CardDimension.Ygo
      end
    )
  end

  def assign_profile(conn, _params) do
    player =
      with player_id when not is_nil(player_id) <- conn.params["player"],
           player <- CardDimension.Accounts.get_player!(player_id) do
        player
      else
        _ -> nil
      end

    conn
    |> assign(
      :player_profile,
      player
    )
  end

  pipeline :ygo_layout do
    plug :put_layout, {CardDimensionWeb.Layouts, "player.html"}
    plug :assign_game, :ygo
  end

  pipeline :mtg_layout do
    plug :put_layout, {CardDimensionWeb.Layouts, "player.html"}
    plug :assign_game, :mtg
  end

  pipeline :player_profile do
    plug :assign_profile
  end

  scope "/", CardDimensionWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/login", PlayerSessionController, :login_show
    post "/login", PlayerSessionController, :login_create 
    delete "/logout", PlayerSessionController, :login_delete
  end


  # Other scopes may use custom stacks.
  # scope "/api", CardDimensionWeb do
  #   pipe_through :api
  # end

  ## Authentication routes
  scope "/", CardDimensionWeb do
    pipe_through [:browser, :require_authenticated_player]

    ## Just so the legacy printed boosters don't break the URL
    get "/boosters/redeem", BoosterController, :redeem_booster

    get "/player/settings", SettingController, :index
    put "/player/settings/update-password", SettingController, :update_password

    scope "/ygo" do
      pipe_through [:ygo_layout, :player_profile]

      get "/players", PlayerController, :index
      scope "/players/:player" do
        get "/", CardController, :index
        get "/cards", CardController, :index
        get "/cards/:card", CardController, :show
        resources "/trades", TradeController, except: [:delete]
        resources "/decks", DeckController
      end

      get "/", GameController, :index
      put "/trades/:trade/cards", TradeController, :add_card
      delete "/trades/:trade/cards/:card", TradeController, :delete_card

      get "/cards", CardController, :index
      get "/cards/:card", CardController, :show
      put "/cards/:card_id/copies/:copy_id", CardController, :update_copy
      resources "/trades", TradeController, except: [:delete]
      resources "/decks", DeckController
      put "/decks/:deck/add-cards", DeckController, :add_cards
      put "/decks/:deck/update-cards", DeckController, :update_cards
      post "/decks/:deck/import-cards", DeckController, :import_cards
      delete "/decks/:deck/delete-cards/:card", DeckController, :delete_card
    end

    scope "/mtg" do
      pipe_through [:mtg_layout, :player_profile]

      get "/players", PlayerController, :index
      scope "/players/:player" do
        get "/", CardController, :index
        get "/cards", CardController, :index
        get "/cards/:card", CardController, :show
        resources "/trades", TradeController, except: [:delete]
        resources "/decks", DeckController
      end

      get "/", GameController, :index
      resources "/trades", TradeController, except: [:delete]
      put "/trades/:trade/cards", TradeController, :add_card
      delete "/trades/:trade/cards/:card", TradeController, :delete_card
      put "/cards/:card_id/copies/:copy_id", CardController, :update_copy
      get "/cards", CardController, :index
      get "/cards/:card", CardController, :show
      resources "/decks", DeckController
      put "/decks/:deck/add-cards", DeckController, :add_cards
      put "/decks/:deck/update-cards", DeckController, :update_cards
      post "/decks/:deck/import-cards", DeckController, :import_cards
      delete "/decks/:deck/delete-cards/:card", DeckController, :delete_card

      get "/boosters", BoosterController, :index
      get "/boosters/redeem", BoosterController, :show_booster
      post "/boosters/redeem", BoosterController, :redeem_booster
      get "/boosters/generate", BoosterController, :generate
    end

    post "/players/update-password", PlayerSessionController, :update_password
  end

  scope "/", CardDimensionWeb do
    pipe_through [:browser]

    live_session :current_player,
      on_mount: [{CardDimensionWeb.PlayerAuth, :mount_current_scope}] do
      live "/players/log-in", PlayerLive.Login, :new
      live "/players/log-in/:token", PlayerLive.Confirmation, :new
    end

    post "/players/log-in", PlayerSessionController, :create
    delete "/players/log-out", PlayerSessionController, :delete
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:card_dimension, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: SandboxPhoenixWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
