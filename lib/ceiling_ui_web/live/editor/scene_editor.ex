defmodule CeilingUIWeb.Live.Editor.SceneEditor do
  use CeilingUIWeb, :live_component

  alias CeilingUI.Contexts.LGBT50
  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.Models.Scene
  alias CeilingUI.Models.Scene.Frame
  alias CeilingUI.Models.Scene.Frame.Line
  alias CeilingUI.Models.Scene.Frame.Line.Segment
  alias CeilingUIWeb.Components.LEDsComponent
  alias Ecto.Changeset

  embed_templates "scene_editor/*"

  @impl true
  def update(assigns, socket) do
    assigns =
      assigns
      |> Map.put_new(:config, LGBT50.config())
      |> Map.put_new(:current_frame_index, 0)
      |> Map.put_new(:current_line_index, 0)
      |> Map.put_new(:current_segment_index, 0)
      |> Map.put_new(:form, to_form(Scenes.changeset(assigns.scene, %{})))
      |> Map.put_new(:led_component_assigns, LEDsComponent.assigns())

    {:ok, assign(socket, assigns)}
  end

  @impl true
  def handle_event("set_frame", %{"index" => index_string}, socket) do
    case Integer.parse(index_string, 10) do
      {index, _} when is_integer(index) -> {:noreply, assign(socket, :current_frame_index, index)}
      _error -> {:noreply, socket}
    end
  end

  @impl true
  def handle_event("add_frame", _params, socket) do
    changeset = socket.assigns.form.source
    new_frame = %Frame{lines: []}
    frames = Changeset.get_field(changeset, :frames) ++ [new_frame]
    changeset_with_new_frame = Changeset.put_embed(changeset, :frames, frames)
    form_with_new_frame = to_form(changeset_with_new_frame)
    {:noreply, assign(socket, :form, form_with_new_frame)}
  end

  @impl true
  def handle_event("remove_frame", %{"index" => frame_index_string}, socket) do
    {frame_index_string, _} = Integer.parse(frame_index_string, 10)

    changeset = socket.assigns.form.source
    frames = List.delete_at(Changeset.get_field(changeset, :frames), frame_index_string)
    changeset_without_frame = Changeset.put_embed(changeset, :frames, frames)
    form_without_frame = to_form(changeset_without_frame)
    {:noreply, assign(socket, :form, form_without_frame)}
  end

  @impl true
  def handle_event(
        "select_segment",
        %{"line" => line_index_string, "segment" => segment_index_string},
        socket
      ) do
    with {line_index, _} <- Integer.parse(line_index_string, 10),
         {segment_index, _} <- Integer.parse(segment_index_string, 10) do
      socket =
        socket
        |> assign(:current_line_index, line_index)
        |> assign(:current_segment_index, segment_index)

      {:noreply, socket}
    else
      _ -> {:noreply, socket}
    end
  end

  @impl true
  def handle_event("validate", %{"scene" => params}, socket) do
    form =
      socket.assigns.scene
      |> Scenes.validate(params)
      |> to_form()

    {:noreply, assign(socket, form: form)}
  end

  @impl true
  def handle_event("save", %{"scene" => params}, socket) do
    case socket.assigns.save.(socket.assigns.scene, params) do
      {:ok, %Scene{} = scene} -> socket.assigns.on_save.(scene, socket)
      {:error, %Changeset{} = changeset} -> {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  def get_frames(assigns) do
    Ecto.Changeset.get_field(assigns.form.source, :frames)
  end

  def get_current_frame(assigns) do
    frames = get_frames(assigns)
    Enum.at(frames, assigns.current_frame_index)
  end

  def get_current_segment(assigns) do
    with %Frame{} = current_frame <- get_current_frame(assigns),
         %Line{} = current_line <- Enum.at(current_frame.lines, assigns.current_line_index),
         %Segment{} = current_segment <-
           Enum.at(current_line.segments || [], assigns.current_segment_index) do
      current_segment
    else
      _ -> nil
    end
  end

  def compiled_frame(assigns) do
    if get_current_frame(assigns) do
      scene_with_frames = Map.put(assigns.scene, :frames, get_frames(assigns))
      LGBT50.compile_frame(scene_with_frames, assigns.current_frame_index)
    else
      LGBT50.empty_frame()
    end
  end

  def get_segment(assigns, frame_index, line_index, segment_index) do
    frames = Ecto.Changeset.get_field(assigns.form.source, :frames)

    with %Frame{} = frame <- Enum.at(frames || [], frame_index),
         %Line{} = line <- Enum.at(frame.lines || [], line_index),
         %Segment{} = segment <- Enum.at(line.segments || [], segment_index) do
      segment
    else
      _ -> %Segment{color: "#000000"}
    end
  end
end
