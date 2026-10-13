defmodule CardDimension.Ygo.YgoCard do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{YgoCard, YgoProduct}

  @derive {Jason.Encoder, only: [:id, :name, :set_code, :description, :image_url, :typeline, :type, :race, :frame_type, :atk, :def, :level, :attribute]}
  schema "ygo_cards" do
    field :ygo_id, :integer
    field :name
    field :set_code
    field :description
    field :image_url
    field :typeline, {:array, :string}
    field :type
    field :race
    field :frame_type
    field :atk, :integer
    field :def, :integer
    field :level, :integer
    field :attribute

    belongs_to :ygo_product, YgoProduct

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
      :ygo_product_id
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
      :ygo_product_id
    ])
    |> unique_constraint([:set_code])
  end

  def get_cards() do 
    from(c in YgoCard, where: c.ygo_product_id == 1)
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

    changeset(%YgoCard{}, %{
      ygo_id: card["id"],
      name: card["name"],
      ygo_product_id: set.id,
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
