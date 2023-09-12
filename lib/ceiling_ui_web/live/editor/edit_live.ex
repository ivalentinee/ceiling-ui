defmodule CeilingUIWeb.Editor.EditLive do
  use Phoenix.LiveView
  use CeilingUIWeb.Live.Back

  alias CeilingUI.Contexts.Scenes
  alias CeilingUIWeb.Live.Editor.SceneEditor

  @impl true
  def mount(%{"scene_name" => scene_name}, _session, socket) do
    scene = Scenes.get(scene_name)
    socket = assign(socket, :scene, scene)

    {:ok, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.live_component
      id="scene_editor"
      module={SceneEditor}
      scene={@scene}
      save={&Scenes.update/2}
      on_save={&on_save/2}
    />
    """
  end

  defp on_save(_scene, socket) do
    {:noreply, socket}
  end
end
