defmodule CardDimension.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias CardDimension.Repo

  alias CardDimension.Accounts.{Player, PlayerToken, PlayerNotifier}

  def list_players() do
    Repo.all(Player)
  end

  @doc """
  Gets a player by nickname and password.

  ## Examples

      iex> get_player_by_nickname_and_password("foo@example.com", "correct_password")
      %Player{}

      iex> get_player_by_nickname_and_password("foo@example.com", "invalid_password")
      nil

  """
  def get_player_by_nickname_and_password(nickname, password)
      when is_binary(nickname) and is_binary(password) do
    player = Repo.get_by(Player, nickname: nickname)
    if Player.valid_password?(player, password), do: player
  end

  def get_player_by_id_and_password(nickname, password)
      when is_binary(nickname) and is_binary(password) do
    player = Repo.get_by(Player, id: nickname)
    if Player.valid_password?(player, password), do: player
  end

  @doc """
  Gets a single player.

  Raises `Ecto.NoResultsError` if the Player does not exist.

  ## Examples

      iex> get_player!(123)
      %Player{}

      iex> get_player!(456)
      ** (Ecto.NoResultsError)

  """
  def get_player!(id), do: Repo.get!(Player, id)

  ## Player registration

  @doc """
  Registers a player.

  ## Examples

      iex> register_player(%{field: value})
      {:ok, %Player{}}

      iex> register_player(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def register_player(attrs) do
    %Player{}
    |> Player.registration_changeset(attrs)
    |> Repo.insert()
  end

  ## Settings

  @doc """
  Checks whether the player is in sudo mode.

  The player is in sudo mode when the last authentication was done no further
  than 20 minutes ago. The limit can be given as second argument in minutes.
  """
  def sudo_mode?(player, minutes \\ -20)

  def sudo_mode?(%Player{authenticated_at: ts}, minutes) when is_struct(ts, DateTime) do
    DateTime.after?(ts, DateTime.utc_now() |> DateTime.add(minutes, :minute))
  end

  def sudo_mode?(_player, _minutes), do: false

  @doc """
  Returns an `%Ecto.Changeset{}` for changing the player password.

  See `CardDimension.Accounts.Player.password_changeset/3` for a list of supported options.

  ## Examples

      iex> change_player_password(player)
      %Ecto.Changeset{data: %Player{}}

  """
  def change_player_password(player, attrs \\ %{}, opts \\ []) do
    Player.password_changeset(player, attrs, opts)
  end

  @doc """
  Updates the player password.

  Returns a tuple with the updated player, as well as a list of expired tokens.

  ## Examples

      iex> update_player_password(player, %{password: ...})
      {:ok, {%Player{}, [...]}}

      iex> update_player_password(player, %{password: "too short"})
      {:error, %Ecto.Changeset{}}

  """
  def update_player_password(player, attrs) do
    player
    |> Player.password_changeset(attrs)
    |> update_player_and_delete_all_tokens()
  end

  ## Session

  @doc """
  Generates a session token.
  """
  def generate_player_session_token(player) do
    {token, player_token} = PlayerToken.build_session_token(player)
    Repo.insert!(player_token)
    token
  end

  @doc """
  Gets the player with the given signed token.

  If the token is valid `{player, token_inserted_at}` is returned, otherwise `nil` is returned.
  """
  def get_player_by_session_token(token) do
    {:ok, query} = PlayerToken.verify_session_token_query(token)
    Repo.one(query)
  end

  @doc """
  Gets the player with the given magic link token.
  """
  def get_player_by_magic_link_token(token) do
    with {:ok, query} <- PlayerToken.verify_magic_link_token_query(token),
         {player, _token} <- Repo.one(query) do
      player
    else
      _ -> nil
    end
  end

  @doc """
  Deletes the signed token with the given context.
  """
  def delete_player_session_token(token) do
    Repo.delete_all(from(PlayerToken, where: [token: ^token, context: "session"]))
    :ok
  end

  ## Token helper

  defp update_player_and_delete_all_tokens(changeset) do
    Repo.transact(fn ->
      with {:ok, player} <- Repo.update(changeset) do
        tokens_to_expire = Repo.all_by(PlayerToken, player_id: player.id)

        Repo.delete_all(
          from(t in PlayerToken, where: t.id in ^Enum.map(tokens_to_expire, & &1.id))
        )

        {:ok, {player, tokens_to_expire}}
      end
    end)
  end
end
