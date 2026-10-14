defmodule CardDimension.Mtg.CardModel do
  use Ecto.Schema
  alias CardDimension.Mtg.{Api, Product, CardModel}
  import Ecto.Changeset

  @derive {Jason.Encoder,
           only: [
             :id,
             :name,
             :set_code,
             :number,
             :type_line,
             :image_url,
             :mana_cost,
             :oracle_text,
             :flavor_text,
             :rarity,
             :artist,
             :power,
             :toughness,
             :frame,
             :colors,
             :color_identity,
             :keywords
           ]}
  schema "mtg_card_models" do
    field :name
    field :set_code
    field :number, :integer
    field :type_line
    field :image_url
    field :mana_cost
    field :oracle_text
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

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :set_code,
      :number,
      :name,
      :type_line,
      :image_url,
      :mana_cost,
      :oracle_text,
      :flavor_text,
      :rarity,
      :artist,
      :power,
      :toughness,
      :frame,
      :colors,
      :colors_identity,
      :keywords,
      :product_id
    ])
    |> validate_required([
      :set_code,
      :number,
      :name,
      :type_line,
      :image_url,
      :product_id
    ])
    # TODO: Fix this
    |> unique_constraint([:set, :number])
  end

  def changeset_from_api(set, raw_card) do
    changeset(%CardModel{}, %{
      set_code: set.code <> "-" <> raw_card["collector_number"],
      number: raw_card["collector_number"],
      name: raw_card["name"],
      type_line: raw_card["type_line"],
      keywords: JSON.encode!(raw_card["keywords"]),
      image_url: raw_card["image_uris"]["png"],
      mana_cost: raw_card["mana_cost"],
      oracle_text: raw_card["oracle_text"],
      flavor_text: raw_card["flavor_text"],
      rarity: raw_card["rarity"],
      artist: raw_card["artist"],
      power: raw_card["power"],
      toughness: raw_card["toughness"],
      frame: raw_card["frame"],
      colors: JSON.encode!(raw_card["colors"]),
      color_identity: JSON.encode!(raw_card["color_identity"]),
      product_id: set.id
    })
  end

  def cache_image(card) do
    cache_dir = Application.fetch_env!(:card_dimension, CardDimension)[:cache_dir]
    image_dir = Path.join([cache_dir, "mtg"])
    File.mkdir_p(image_dir)

    image_path = Path.join([image_dir, card.set_code <> ".png"])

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
