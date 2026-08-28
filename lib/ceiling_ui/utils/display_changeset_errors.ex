defmodule CeilingUI.Utils.DisplayChangesetErrors do
  alias Ecto.Changeset

  def display_errors(%Changeset{} = changeset) do
    changeset
    |> traverse_errors()
    |> Jason.encode!()
  end

  def traverse_errors(%Changeset{} = changeset) do
    Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
