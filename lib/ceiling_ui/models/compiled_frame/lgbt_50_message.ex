defmodule CeilingUI.Models.CompiledFrame.LGBT50Message do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    field(:message, :binary)
  end
end
