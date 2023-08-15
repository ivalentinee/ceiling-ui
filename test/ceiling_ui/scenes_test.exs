defmodule CeilingUI.ScenesTest do
  use ExUnit.Case

  alias CeilingUI.Contexts.Scenes

  test "Loads scenes from files without errors", _ do
    Scenes.load_all()
    assert Enum.count(Scenes.all()) == 1
  end
end
