defmodule CeilingUI.Services.LGBT50.Config do
  require Logger

  alias CeilingUI.Models.Config
  alias Ecto.Changeset

  import CeilingUI.Utils.DisplayChangesetErrors

  def get do
    :persistent_term.get(__MODULE__, nil)
  end

  def set(%Config{} = config) do
    :persistent_term.put(__MODULE__, config)
  end

  def load(filename) when is_binary(filename) do
    with {:ok, file} <- File.read(filename),
         {:ok, config_json} <- Jason.decode(file, keys: :atoms),
         changeset <- Config.changeset(%Config{}, config_json),
         {:ok, config = %Config{}} <- Changeset.apply_action(changeset, :insert) do
      set(config)

      Logger.info(
        "Config file '#{filename}' of #{config.width}✕#{config.height} successfully loaded"
      )

      {:ok, config}
    else
      {:error, error = %Changeset{}} ->
        Logger.warning("Config file '#{filename}' loading error: '#{display_errors(error)}'")
        {:error, error}

      {:error, error} ->
        Logger.warning("Config file '#{filename}' loading error: #{inspect(error)}")
        {:error, error}
    end
  end
end
