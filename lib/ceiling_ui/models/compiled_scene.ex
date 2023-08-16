defmodule CeilingUI.Models.CompiledScene do
  use Ecto.Schema

  @primary_key false

  embedded_schema do
    field(:name, :string)
    field(:frame_timeout_ms, :integer)

    embeds_many(:frames, CeilingUI.Models.CompiledScene.CompiledFrame)
  end
end
