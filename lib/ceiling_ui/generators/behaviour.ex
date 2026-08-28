defmodule CeilingUI.Generators.Behaviour do
  alias CeilingUI.Player.SceneRunner.Compiler.Frame

  @callback name() :: binary()
  @callback load(generator_params :: map()) :: map()
  @callback render(data :: map(), current_frame :: Frame) :: map()
end
