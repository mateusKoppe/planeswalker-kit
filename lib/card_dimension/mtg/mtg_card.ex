defmodule CardDimension.Mtg.MtgCard do
  use Ecto.Schema
  alias CardDimension.Mtg.{MtgApi, MtgProduct}
  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:id, :name]}
  schema "mtg_cards" do
    field :name
    field :set_code
    field :number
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
    field :colors
    field :colors_identity
    field :keywords

    belongs_to :mtg_product, MtgProduct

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
      :mtg_product_id
    ])
    |> validate_required([
      :set_code,
      :number,
      :name,
      :type_line,
      :image_url,
      :mana_cost,
      :oracle_text,
      :mtg_product_id
    ])
    # TODO: Fix this
    |> unique_constraint([:set, :number])
  end

  def get_image(card) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    filename = cached_file_name(card)
    image_path = Path.join([cache_dir, String.downcase(card["set"]), "images", filename])

    case File.read(image_path) do
      {:ok, image} -> image
      {:error, _} -> download_card_image(card)
    end
  end

  def download_card_image(card) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    image_path = Path.join([cache_dir, String.downcase(card["set"]), "images"])
    File.mkdir_p(image_path)

    filename = cached_file_name(card)
    image_blob = MtgApi.get_image(card["image_uri"])
    File.write!(Path.join([image_path, filename]), image_blob)

    image_blob
  end

  def cached_file_name(%{"name" => name, "set" => set, "collector_number" => number}) do
    card_file_name = String.replace(name, "//", "_,,_")
    "#{String.upcase(set)}-#{String.pad_leading(number, 3, "0")} - #{card_file_name}.png"
  end

  def format_cards(raw_card) do
    %{
      "name" => raw_card["name"],
      "set" => raw_card["set"],
      "rarity" => raw_card["rarity"],
      "colors" => raw_card["colors"],
      "type_line" => raw_card["type_line"],
      "collector_number" => raw_card["collector_number"],
      "image_uri" => raw_card["image_uris"]["png"]
    }
  end
end
