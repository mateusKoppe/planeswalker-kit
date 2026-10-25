defmodule CardDimension.Mtg.BoosterPackToken do
  def id_to_expansion(1), do: "rav"
  def id_to_expansion(2), do: "gpt"
  def id_to_expansion(3), do: "dis"
  def id_to_expansion(4), do: "mrd"

  def generate(expansion_id) do
    secret_key =
      Application.get_env(:card_dimension, CardDimension.Mtg.BoosterPackToken)[:secret_key]

    seed = :crypto.strong_rand_bytes(2) |> :binary.decode_unsigned()

    payload = <<expansion_id::8, seed::16>>
    full_signature = :crypto.mac(:hmac, :sha256, secret_key, payload)

    <<truncated_sig::binary-size(5), _rest::binary>> = full_signature
    final_binary = payload <> truncated_sig

    ## TODO: Handle errors
    token = Base.url_encode64(final_binary, padding: false)
    %{token: token, seed: seed}
  end

  def verify(token_string) do
    secret_key =
      Application.get_env(:card_dimension, CardDimension.Mtg.BoosterPackToken)[:secret_key]

    with {:ok, binary} <- Base.url_decode64(token_string, padding: false),
         true <- byte_size(binary) == 8,
         <<payload::binary-size(3), signature::binary-size(5)>> <- binary,
         full_expected_signature = :crypto.mac(:hmac, :sha256, secret_key, payload),
         <<expected_sig::binary-size(5), _rest::binary>> = full_expected_signature,
         true <- Plug.Crypto.secure_compare(signature, expected_sig) do
      <<expansion_id::8, seed::16>> = payload

      {:ok, %{seed: seed, expansion: id_to_expansion(expansion_id)}}
    else
      _error ->
        {:error, :invalid_code}
    end
  end
end
