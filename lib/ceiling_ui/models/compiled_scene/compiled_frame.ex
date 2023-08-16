defmodule CeilingUI.Models.CompiledScene.CompiledFrame do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    embeds_many(:lgbt_50_messages, CeilingUI.Models.CompiledScene.Frame.LGBT50Message)
  end
end
