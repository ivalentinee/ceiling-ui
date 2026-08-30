defmodule CeilingUIWeb.API.SceneJSON do
  def index(%{scenes: scenes}) when is_list(scenes) do
    serialized_scenes =
      Enum.map(scenes, fn scene ->
        %{name: scene.name}
      end)

    %{scenes: serialized_scenes}
  end

  def not_found(_) do
    %{result: :not_found}
  end

  def success(_) do
    %{result: :success}
  end

  def error(%{error: error}) do
    %{error: error}
  end
end
