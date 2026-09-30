defmodule PlaneswalkerkitWeb.Router do
  use PlaneswalkerkitWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {PlaneswalkerkitWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", PlaneswalkerkitWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/booster", BoosterController, :index
    get "/booster/redeem", BoosterController, :redeem_booster
    get "/boosters/generate", BoosterController, :generate
    get "/cards/image/:card", CardController, :card_image
  end

  # Other scopes may use custom stacks.
  # scope "/api", PlaneswalkerkitWeb do
  #   pipe_through :api
  # end
end
