defmodule CardDimension.Mtg.Product do
  use Ecto.Schema
  alias CardDimension.Repo
  alias CardDimension.Mtg.{CardModel, Product, Collection, Api}
  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:id, :name]}
  schema "mtg_products" do
    field :name
    field :code
    field :block
    field :type, Ecto.Enum, values: [:expansion]
    field :image_url
    field :released_at, :date

    has_many :cards_models, CardModel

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

  def changeset_from_api(raw_set) do
    changeset(%Product{}, %{
      name: raw_set["name"],
      code: raw_set["code"],
      type: raw_set["set_type"],
      block: raw_set["block"],
      released_at: raw_set["released_at"],
      image_url: raw_set["icon_svg_uri"]
    })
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
end
