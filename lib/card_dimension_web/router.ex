defmodule CardDimensionWeb.Router do
  use CardDimensionWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CardDimensionWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", CardDimensionWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/boosters", BoosterController, :index
    get "/boosters/redeem", BoosterController, :redeem_booster
    get "/boosters/generate", BoosterController, :generate
    get "/cards/image/:card", CardController, :card_image
    get "/cards", CardController, :index
  end

  # Other scopes may use custom stacks.
  # scope "/api", CardDimensionWeb do
  #   pipe_through :api
  # end
end
