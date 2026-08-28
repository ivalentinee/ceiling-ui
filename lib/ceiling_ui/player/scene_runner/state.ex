defmodule CeilingUI.Player.SceneRunner.State do
  alias CeilingUI.Generators.Collection, as: Generators
  alias CeilingUI.Scenes.Scene

  @enforce_keys [
    :scene,
    :generator,
    :frame,
    :timer,
    :frame_compiler
  ]
  defstruct @enforce_keys

  def build_state_from_scene(%Scene{} = scene, timer)
      when is_pid(timer) do
    generator = Generators.find(scene)

    %__MODULE__{
      scene: scene,
      generator: generator,
      frame: nil,
      timer: timer,
      frame_compiler: nil
    }
  end

  def frame_timeout(%Scene{} = scene) do
    min_frame_timeout = Application.get_env(:ceiling_ui, :config).min_frame_timeout

    if scene.frame_timeout > min_frame_timeout do
      scene.frame_timeout
    else
      min_frame_timeout
    end
  end
end
