defmodule CeilingUI.Runner.ZoneRunner.State do
  alias CeilingUI.Config.Layout.Zone
  alias CeilingUI.Generators.Collection, as: Generators
  alias CeilingUI.Scenes.Scene

  @enforce_keys [
    :zone,
    :scene,
    :generator,
    :frame,
    :timer,
    :render
  ]
  defstruct @enforce_keys

  def blank_state(%{zone: %Zone{} = zone}) do
    %__MODULE__{
      zone: zone,
      scene: nil,
      generator: nil,
      frame: nil,
      timer: nil,
      render: nil
    }
  end

  def build_state_from_scene(%__MODULE__{} = state, %Scene{} = scene) do
    generator = Generators.find(scene)

    %__MODULE__{
      zone: state.zone,
      scene: scene,
      generator: generator,
      frame: nil,
      timer: nil,
      render: nil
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
