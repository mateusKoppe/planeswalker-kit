defmodule CardDimension.Accounts.PlayerToken do
  use Ecto.Schema
  import Ecto.Query
  alias CardDimension.Accounts.PlayerToken

  @hash_algorithm :sha256
  @rand_size 32

  # It is very important to keep the magic link token expiry short,
  @session_validity_in_days 14

  schema "players_tokens" do
    field :token, :binary
    field :context, :string
    field :sent_to, :string
    field :authenticated_at, :utc_datetime
    belongs_to :player, CardDimension.Accounts.Player, type: :string

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc """
  Generates a token that will be stored in a signed place,
  such as session or cookie. As they are signed, those
  tokens do not need to be hashed.

  The reason why we store session tokens in the database, even
  though Phoenix already provides a session cookie, is because
  Phoenix's default session cookies are not persisted, they are
  simply signed and potentially encrypted. This means they are
  valid indefinitely, unless you change the signing/encryption
  salt.

  Therefore, storing them allows individual player
  sessions to be expired. The token system can also be extended
  to store additional data, such as the device used for logging in.
  You could then use this information to display all valid sessions
  and devices in the UI and allow users to explicitly expire any
  session they deem invalid.
  """
  def build_session_token(player) do
    token = :crypto.strong_rand_bytes(@rand_size)
    dt = player.authenticated_at || DateTime.utc_now(:second)
    {token, %PlayerToken{token: token, context: "session", player_id: player.id, authenticated_at: dt}}
  end

  @doc """
  Checks if the token is valid and returns its underlying lookup query.

  The query returns the player found by the token, if any, along with the token's creation time.

  The token is valid if it matches the value in the database and it has
  not expired (after @session_validity_in_days).
  """
  def verify_session_token_query(token) do
    query =
      from token in by_token_and_context_query(token, "session"),
        join: player in assoc(token, :player),
        where: token.inserted_at > ago(@session_validity_in_days, "day"),
        select: {%{player | authenticated_at: token.authenticated_at}, token.inserted_at}

    {:ok, query}
  end

  defp build_hashed_token(player, context, sent_to) do
    token = :crypto.strong_rand_bytes(@rand_size)
    hashed_token = :crypto.hash(@hash_algorithm, token)

    {Base.url_encode64(token, padding: false),
     %PlayerToken{
       token: hashed_token,
       context: context,
       sent_to: sent_to,
       player_id: player.id
     }}
  end

  defp by_token_and_context_query(token, context) do
    from PlayerToken, where: [token: ^token, context: ^context]
  end
end
