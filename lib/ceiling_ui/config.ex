defmodule CeilingUI.Config do
  use Ecto.Schema

  import Ecto.Changeset

  alias CeilingUI.Utils.DisplayChangesetErrors

  @primary_key false
  @encodings ["binary", "characters"]

  embedded_schema do
    field(:min_frame_timeout, :integer)
    field(:device_path, :string)
    field(:encoding, :string, default: Enum.at(@encodings, 0))

    embeds_one(:layout, CeilingUI.Config.Layout)
  end

  def load(filename) when is_binary(filename) do
    with {:ok, file} <- File.read(filename),
         {:ok, config_params} <- decode(file, filename),
         changeset <- changeset(%__MODULE__{}, config_params),
         {:ok, config = %__MODULE__{}} <- apply_action(changeset, :insert) do
      {:ok, config}
    else
      {:error, changeset = %Ecto.Changeset{}} ->
        {:error, :config_load_error, DisplayChangesetErrors.display_errors(changeset)}

      {:error, error} ->
        {:error, :config_load_error, error}
    end
  end

  defp decode(file, filename) do
    case Path.extname(filename) do
      ".toml" -> TomlElixir.decode(file)
      ".json" -> Jason.decode(file)
    end
  end

  def changeset(struct, params) do
    struct
    |> cast(params, [:min_frame_timeout, :device_path, :encoding])
    |> cast_embed(:layout, required: true)
    |> validate_required([:min_frame_timeout, :device_path])
    |> validate_number(:min_frame_timeout, greater_than: 0)
    |> validate_inclusion(:encoding, @encodings)
  end
end
