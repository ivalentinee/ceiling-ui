defmodule CeilingUIWeb.EditorLive do
  use Phoenix.LiveView

  alias CeilingUI.Contexts.LGBT50
  alias CeilingUI.Contexts.Scenes

  @impl true
  def mount(_params, _session, socket) do
    scenes = Scenes.all()

    socket =
      socket
      |> assign(:config, LGBT50.config())
      |> assign(:scenes, scenes)

    {:ok, socket}
  end

  @impl true
  def handle_event("new", _value, socket) do
    {:noreply, push_navigate(socket, to: "/editor/new")}
  end

  @impl true
  def handle_event("edit", %{"name" => scene_name}, socket) do
    {:noreply, push_navigate(socket, to: "/editor/edit/#{scene_name}")}
  end

  @impl true
  def handle_event("back", %{"href" => href}, socket) do
    {:noreply, push_navigate(socket, to: href)}
  end
end
