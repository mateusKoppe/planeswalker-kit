defmodule CardDimension.Ygo.CardModel do
  import Ecto.Query
  import Ecto.Changeset
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Ygo.{CardModel, Product, Card, Api}

  @derive {Jason.Encoder,
           only: [
             :id,
             :name,
             :description,
             :image_url,
             :type,
             :race,
             :frame_type,
             :atk,
             :def,
             :level,
             :attribute
           ]}
  @primary_key {:id, :string, autogenerate: false}
  schema "ygo_card_models" do
    field :ygo_id, :integer
    field :name
    field :description
    field :flavor_text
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
      :id,
      :ygo_id,
      :name,
      :description,
      :flavor_text,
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
      :id,
      :ygo_id,
      :name,
      :image_url,
      :type,
      :race,
      :frame_type,
      :product_id
    ])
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
          &(Regex.compile!(set.code <> "-\\d+") |> Regex.match?(&1["set_code"]))
        )

    changeset(%CardModel{}, %{
      id: card_set["set_code"],
      ygo_id: card["id"],
      name: card["name"],
      product_id: set.id,
      description: if(card["frameType"] != "normal", do: card["desc"], else: ""),
      flavor_text: if(card["frameType"] == "normal", do: card["desc"], else: ""),
      image_url: "https://images.ygoprodeck.com/images/cards/#{card["id"]}.jpg",
      typeline: card["typeline"],
      type: card["type"],
      race: card["race"],
      frame_type: card["frameType"],
      atk: card["atk"],
      def: card["def"],
      level: card["level"],
      attribute: card["attribute"]
    })
  end

  def cache_image(card) do
    cache_dir = Application.fetch_env!(:card_dimension, CardDimension)[:cache_dir]
    image_dir = Path.join([cache_dir, "ygo"])
    File.mkdir_p(image_dir)

    image_path = Path.join([image_dir, "#{card.ygo_id}.jpg"])

    if File.exists?(image_path) do
      {:ok, was_cached?: true}
    else
      image_response = Req.get!(card.image_url)
      image_blob = image_response.body
      File.write!(image_path, image_blob)
      IO.puts("Image #{image_path} saved.")
      {:ok, was_cached?: false}
    end
  end
end
