defmodule CeilingUIWeb.Editor.NewLive do
  use Phoenix.LiveView
  use CeilingUIWeb.Live.Back

  alias CeilingUI.Contexts.Scenes
  alias CeilingUIWeb.Live.Editor.SceneEditor

  @impl true
  def mount(_params, _session, socket) do
    scene = Scenes.new()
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
      save={&Scenes.create/2}
      on_save={&on_save/2}
    />
    """
  end

  defp on_save(scene, socket) do
    {:noreply, push_navigate(socket, to: "/editor/edit/#{scene.name}")}
  end
end
