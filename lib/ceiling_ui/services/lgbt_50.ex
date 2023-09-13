defmodule CeilingUI.Services.LGBT50 do
  use Supervisor

  alias CeilingUI.Contexts.LGBT50

  def start_link(init_arg) do
    Supervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @impl true
  def init(_init_arg) do
    children = [
      CeilingUI.Services.LGBT50.SceneRunner,
      CeilingUI.Services.LGBT50.Transmitter,
      CeilingUI.Services.LGBT50.Player
    ]

    case LGBT50.load_config(Application.get_env(:ceiling_ui, :lgbt_50_config_path)) do
      {:ok, _config} -> Supervisor.init(children, strategy: :one_for_one)
      error -> error
    end
  end
end
