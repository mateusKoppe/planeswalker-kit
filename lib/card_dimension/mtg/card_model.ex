defmodule CardDimension.Mtg.CardModel do
  use Ecto.Schema
  alias CardDimension.Mtg.{Api, Product, CardModel, Card}
  import Ecto.Changeset

  @derive {Jason.Encoder, except: [:__meta__, :cards, :product]}
  @primary_key {:id, :string, autogenerate: false}
  schema "mtg_card_models" do
    field :name
    field :typeline
    field :image_url
    field :mana_cost
    field :description
    field :flavor_text
    ## Shoule be a enum 
    field :rarity, Ecto.Enum, values: [common: 1, uncommon: 2, rare: 3, mythic: 4, special: 5]
    field :artist
    field :power
    field :toughness
    field :frame
    field :colors, {:array, :string}, default: []
    field :color_identity, {:array, :string}, default: []
    field :keywords, {:array, :string}, default: []

    belongs_to :product, Product
    has_many :cards, Card

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :id,
      :name,
      :typeline,
      :image_url,
      :mana_cost,
      :description,
      :flavor_text,
      :rarity,
      :artist,
      :power,
      :toughness,
      :frame,
      :colors,
      :color_identity,
      :keywords,
      :product_id
    ])
    |> validate_required([
      :id,
      :name,
      :typeline,
      :image_url,
      :product_id
    ])
  end

  def changeset_from_api(set, raw_card) do
    changeset(%CardModel{}, %{
      id:
        String.upcase(set.code) <> "-" <> String.pad_leading(raw_card["collector_number"], 3, "0"),
      name: raw_card["name"],
      typeline: raw_card["type_line"],
      keywords: raw_card["keywords"],
      image_url: raw_card["image_uris"]["png"],
      mana_cost: raw_card["mana_cost"],
      description: raw_card["oracle_text"],
      flavor_text: raw_card["flavor_text"],
      rarity: raw_card["rarity"],
      artist: raw_card["artist"],
      power: raw_card["power"],
      toughness: raw_card["toughness"],
      frame: raw_card["frame"],
      colors: raw_card["colors"],
      color_identity: raw_card["typeline"],
      product_id: set.id
    })
  end

  def cache_image(card) do
    cache_dir = Application.fetch_env!(:card_dimension, CardDimension)[:cache_dir]
    image_dir = Path.join([cache_dir, "mtg"])
    File.mkdir_p(image_dir)

    image_path = Path.join([image_dir, card.id <> ".png"])

    if File.exists?(image_path) do
      {:ok, was_cached?: true}
    else
      image_blob = Api.get_image(card.image_url)
      File.write!(image_path, image_blob)
      IO.puts("Image #{image_path} saved.")
      {:ok, was_cached?: false}
    end
  end
end
