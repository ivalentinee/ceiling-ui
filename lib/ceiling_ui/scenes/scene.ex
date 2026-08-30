defmodule CeilingUI.Scenes.Scene do
  use Ecto.Schema

  import Ecto.Changeset

  alias CeilingUI.Generators.Collection, as: Generators
  alias CeilingUI.Utils.DisplayChangesetErrors

  @primary_key false
  @derive {Jason.Encoder, only: [:name, :frame_timeout, :generator]}

  embedded_schema do
    field(:name, :string)
    field(:filename, :string)
    field(:frame_timeout, :integer)
    field(:generator, :map)
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:name, :filename, :frame_timeout])
    |> cast_generator(params)
    |> validate_required([:name, :filename, :frame_timeout, :generator])
    |> validate_number(:frame_timeout, greater_than: 0)
  end

  defp cast_generator(changeset, params) do
    generator_name = get_in(params, ["generator", "name"])
    generator = Generators.find(generator_name)

    if generator do
      case generator.load(Map.get(params, "generator")) do
        {:ok, generator_data} ->
          put_change(changeset, :generator, Map.put(generator_data, :name, generator_name))

        {:error, data_changeset} ->
          error = DisplayChangesetErrors.display_errors(data_changeset)
          add_error(changeset, :generator, error)
      end
    else
      changeset
    end
  end
end
