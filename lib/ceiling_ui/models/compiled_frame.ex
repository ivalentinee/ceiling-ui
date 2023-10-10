defmodule CeilingUI.Models.CompiledFrame do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    embeds_many(:lines, CeilingUI.Models.CompiledFrame.Line)
    embeds_many(:lgbt_50_messages, CeilingUI.Models.CompiledFrame.LGBT50Message)
    field(:lgbt_50_full_message, :binary)
  end
end
