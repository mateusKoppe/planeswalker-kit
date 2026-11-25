defmodule CardDimensionWeb.SettingController do
  use CardDimensionWeb, :controller

  alias CardDimension.Accounts
  alias CardDimensionWeb.PlayerAuth

  def index(conn, _params) do
    conn
    |> render(:index)
  end

  def update_password(conn, %{"player" => player_params} = params) do
    player = conn.assigns.current_scope.player
    true = Accounts.sudo_mode?(player)
    {:ok, {_player, expired_tokens}} = Accounts.update_player_password(player, player_params)

    # disconnect all existing LiveViews with old sessions
    PlayerAuth.disconnect_sessions(expired_tokens)

    conn
    |> redirect(to: ~p"/player/settings?msg='password-changed'")
  end

end
