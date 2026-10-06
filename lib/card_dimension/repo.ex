defmodule CardDimension.Repo do
  use Ecto.Repo,
    otp_app: :card_dimension,
    adapter: Ecto.Adapters.MyXQL
end
