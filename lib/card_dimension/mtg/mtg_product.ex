defmodule CardDimension.Mtg.MtgProduct do
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Mtg.{MtgCard, MtgProduct, Collection, MtgApi}
  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:id, :name]}
  schema "mtg_products" do
    field :name
    field :code
    field :block
    field :type, Ecto.Enum, values: [:expansion]
    field :image_url
    field :released_at, :date

    has_many :mtg_cards, MtgCard

    timestamps()
  end

  def changeset(card, params \\ %{}) do
    card
    |> cast(params, [
      :name,
      :code,
      :type,
      :block,
      :image_url
    ])
    |> validate_required([
      :name,
      :code,
      :type
    ])
    |> unique_constraint([:code])
  end

  def save_set(set_code) do

    with {:ok, res_set} <- MtgApi.get_set_info(set_code) do
      set = res_set.body

      raw_cards =
        MtgApi.get_cards(%{"set" => set_code, "order" => "set", "unique" => "art"})

      Repo.transact(fn ->
        set =
          changeset(%MtgProduct{}, %{
            name: set["name"],
            code: set["code"],
            type: set["set_type"],
            block: set["block"],
            released_at: set["released_at"],
            image_url: set["icon_svg_uri"]
          })
          |> Repo.insert!()

        cards =
          raw_cards
          |> Enum.map(fn raw_card ->
            MtgCard.changeset(%MtgCard{}, %{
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
              mtg_product_id: set.id
            })
            |> Repo.insert()
          end)

        {:ok, {set, cards}}
      end)
    end
  end

  def expansion_config("mrd"), do: pack_config_classic_draft()
  def expansion_config("dst"), do: pack_config_classic_draft()
  def expansion_config("5dn"), do: pack_config_classic_draft()
  def expansion_config("chk"), do: pack_config_classic_draft()
  def expansion_config("bok"), do: pack_config_classic_draft()
  def expansion_config("sok"), do: pack_config_classic_draft()
  def expansion_config("rav"), do: pack_config_classic_draft()
  def expansion_config("gpt"), do: pack_config_classic_draft()
  def expansion_config("dis"), do: pack_config_classic_draft()
  def expansion_config(_other), do: raise("Invalid SET")

  def color_balance(pack) do
    target_colors = ["W", "U", "B", "R", "G"]

    validate_color = fn color ->
      Enum.any?(pack, fn card -> color in card["colors"] end)
    end

    Enum.all?(target_colors, validate_color)
  end

  def pack_config_classic_draft do
    %{
      get: [
        [filter: [config_filter_rarity("common"), config_remove_basic_land()], amount: 11],
        [filter: [config_filter_rarity("uncommon")], amount: 3],
        [filter: [config_filter_rarity("rare")], amount: 1]
      ],
      validate: [
        &color_balance/1
      ]
    }
  end

  def config_remove_basic_land(), do: &(not String.contains?(&1["type_line"], "Basic Land"))
  def config_filter_rarity(rarity), do: &(&1["rarity"] == rarity)

  def get_expansion(set) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    cache_set_file = "#{cache_dir}/#{set}/set_cards.json"

    cards =
      File.read!(cache_set_file) |> JSON.decode!()

    config = expansion_config(set)

    {config, cards}
  end

  def download_expansion(set) do
    raw_cards =
      MtgApi.get_cards(%{"set" => set, "order" => "set", "unique" => "art"})

    # cards = raw_cards |> Enum.map(&MtgCard.format_cards/1)

    Enum.each(
      raw_cards,
      &(%MtgCard{}
        |> MtgCard.changeset(%{
          set: &1["set"],
          set_name: &1["set_name"],
          number: &1["collector_number"],
          name: &1["name"],
          type_line: &1["type_line"],
          keywords: JSON.encode!(&1["keywords"]),
          image_url: &1["image_uris"]["png"],
          mana_cost: &1["mana_cost"],
          oracle_text: &1["oracle_text"],
          flavor_text: &1["flavor_text"],
          rarity: &1["rarity"],
          artist: &1["artist"],
          power: &1["power"],
          toughness: &1["toughness"],
          frame: &1["frame"],
          colors: JSON.encode!(&1["colors"]),
          color_identity: JSON.encode!(&1["color_identity"])
        })
        |> Repo.insert())
    )

    # cache_cards(set, cards)
    # download_expansion_images(set, cards)
  end

  def download_expansion_images(set, cards) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    cache_set_images = Path.join([cache_dir, set, "images"])
    Collection.save_cards(cards, cache_set_images, with_id: false)
  end

  def cache_cards(set, cards) do
    cache_dir = Application.get_env(:card_dimension, CardDimension)[:cache_dir]
    set_folder = Path.join([cache_dir, set])
    File.mkdir_p(set_folder)

    cache_set_file = "#{set_folder}/set_cards.json"

    json = JSON.encode!(cards)
    File.write!(cache_set_file, json)
  end
end
