defmodule CeilingUI.Generators.Collection do
  alias CeilingUI.Scenes.Scene

  @list [
    __MODULE__.Frames.Generator
  ]

  def find(name) when is_binary(name) do
    Enum.find(@list, fn item ->
      item.name() == name
    end)
  end

  def find(%Scene{generator: %{name: name}}) when is_binary(name) do
    Enum.find(@list, fn item ->
      item.name() == name
    end)
  end

  def find(nil), do: nil
end
