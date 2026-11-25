defmodule CardDimensionWeb.PlayerSessionController do
  use CardDimensionWeb, :controller

  alias CardDimension.Accounts
  alias CardDimensionWeb.PlayerAuth

  def login_show(conn, _params) do
    conn |> render(:login)
  end

  def login_create(conn, %{"player" => player_params}) do
    %{"nickname" => nickname, "password" => password} = player_params

    if player = Accounts.get_player_by_nickname_and_password(nickname, password) do
      conn
      |> PlayerAuth.log_in_player(player, player_params)
    else
      conn
      |> redirect(to: ~p"/login?msg='invalid-password'")
    end
  end

  def login_delete(conn, _params) do
    conn
    |> PlayerAuth.log_out_player()
  end

  def create(conn, %{"_action" => "confirmed"} = params) do
    create(conn, params, "Player confirmed successfully.")
  end

  def create(conn, params) do
    create(conn, params, "Welcome back!")
  end

  defp create(conn, %{"player" => player_params}, info) do
    %{"nickname" => nickname, "password" => password} = player_params

    if player = Accounts.get_player_by_nickname_and_password(nickname, password) do
      conn
      |> put_flash(:info, info)
      |> PlayerAuth.log_in_player(player, player_params)
    else
      conn
      |> put_flash(:error, "Login invalido")
      |> put_flash(:nickname, String.slice(nickname, 0, 160))
      |> redirect(to: ~p"/players/log-in")
    end
  end

  def delete(conn, _params) do
    conn
    |> put_flash(:info, "Logged out successfully.")
    |> PlayerAuth.log_out_player()
  end
end
