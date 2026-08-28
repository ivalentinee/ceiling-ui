defmodule CeilingUIWeb.API.SceneJSON do
  def index(%{scenes: scenes}) when is_list(scenes) do
    Enum.map(scenes, fn scene ->
      %{name: scene.name, type: Map.get(scene.generator, :name)}
    end)
  end

  def success(_) do
    %{result: :success}
  end
end
