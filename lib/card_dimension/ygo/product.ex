defmodule CardDimension.Ygo.Product do
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{Api, CardModel, Product}

  @derive {Jason.Encoder, only: [:id, :name]}
  schema "ygo_products" do
    field :name
    field :code
    field :type, Ecto.Enum, values: [:expansion, :reprint, :tournament_pack]
    field :image_url
    field :released_at, :date

    has_many :card_models, CardModel

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :name,
      :code,
      :type,
      :image_url,
      :released_at
    ])
    |> validate_required([
      :name,
      :code,
      :type,
      :released_at
    ])
    |> unique_constraint([:code])
  end

  def changeset_from_api(type, set_info) do
    Product.changeset(%Product{}, %{
      name: set_info["set_name"],
      code: set_info["set_code"],
      type: type,
      released_at: set_info["tcg_date"],
      image_url: ""
    })
  end

  def save_set(set_name, type) do
    with {:ok, res_info} <- Api.get_sets_info(),
         {:ok, res_cards} <- Api.get_set_cards(set_name) do
      set_info =
        res_info.body
        |> Enum.find(&(&1["set_name"] == set_name))

      Repo.transact(fn ->
        set =
          changeset(%Product{}, %{
            name: set_info["set_name"],
            code: set_info["set_code"],
            type: type,
            released_at: set_info["tcg_date"],
            image_url: ""
          })
          |> Repo.insert!()

        cards =
          res_cards.body["data"]
          |> Enum.map(fn raw_card ->
            change_set = CardModel.changeset_from_api(raw_card, set)
            ## Some sets have invalid set-codes, like Europe Magic Ruler
            if Map.has_key?(change_set.changes, :set_code), do: Repo.insert!(change_set)
          end)

        {:ok, [set, cards]}
      end)
    end
  end
end
