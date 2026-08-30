defmodule CeilingUI.Generators.Behaviour do
  alias CeilingUI.Config.Layout.Zone
  alias CeilingUI.Runner.ZoneRunner.Render.Frame

  @callback name() :: binary()
  @callback load(generator_params :: map()) :: map()
  @callback render(data :: map(), zone :: %Zone{}, current_frame :: %Frame{}) :: %Frame{}
end
