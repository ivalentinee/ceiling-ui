defmodule CeilingUIWeb.API.SceneJSON do
  def index(%{scenes: scenes}) when is_list(scenes) do
    Enum.map(scenes, fn scene ->
      %{
        name: scene.name,
        frame_count: Enum.count(scene.frames)
      }
    end)
  end

  def success(_) do
    %{result: :success}
  end
end
