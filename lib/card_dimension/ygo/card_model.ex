defmodule CardDimension.Ygo.CardModel do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{CardModel, Product, Card}

  # TODO: Handle :typeline,
  @derive {Jason.Encoder, only: [:id, :name, :set_code, :description, :image_url,  :type, :race, :frame_type, :atk, :def, :level, :attribute]}
  schema "ygo_card_models" do
    field :ygo_id, :integer
    field :name
    field :set_code
    field :description
    field :image_url
    field :typeline, {:array, :string}, default: []
    field :type
    field :race
    field :frame_type
    field :atk, :integer
    field :def, :integer
    field :level, :integer
    field :attribute

    belongs_to :product, Product
    has_many :cards, Card

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :ygo_id,
      :name,
      :set_code,
      :set_code,
      :description,
      :image_url,
      :typeline,
      :type,
      :race,
      :frame_type,
      :atk,
      :def,
      :level,
      :attribute,
      :product_id
    ])
    |> validate_required([
      :ygo_id,
      :name,
      :set_code,
      :description,
      :image_url,
      :typeline,
      :type,
      :race,
      :frame_type,
      :product_id
    ])
    |> unique_constraint([:set_code])
  end

  def get_cards() do 
    from(c in CardModel, where: c.product_id == 1)
      |> Repo.all()
  end

  def changeset_from_api(card, set) do
    card_set =
      Enum.find(
        card["card_sets"],
        &String.contains?(&1["set_code"], set.code <> "-EN")
      ) ||
        Enum.find(
          card["card_sets"],
          &Regex.compile!(set.code <> "-\\d+") |> Regex.match?(&1["set_code"])
        )

    changeset(%CardModel{}, %{
      ygo_id: card["id"],
      name: card["name"],
      product_id: set.id,
      set_code: card_set["set_code"],
      description: card["desc"],
      image_url: "https://images.ygoprodeck.com/images/cards/#{card["id"]}.jpg",
      typeline: JSON.encode!(card["typeline"]),
      type: card["type"],
      race: card["race"],
      frame_type: card["frameType"],
      atk: card["atk"],
      def: card["def"],
      level: card["level"],
      attribute: card["attribute"]
    })
  end
end
