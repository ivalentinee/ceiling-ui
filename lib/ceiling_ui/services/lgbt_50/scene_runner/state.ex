defmodule CeilingUI.Services.LGBT50.SceneRunner.State do
  @enforce_keys [
    :scene,
    :current_frame,
    :next_frame,
    :frame_index,
    :timer,
    :frame_compiler,
    :frame_displayed_at
  ]
  defstruct @enforce_keys
end
