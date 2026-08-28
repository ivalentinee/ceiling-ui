defmodule CeilingUI.Scenes.PubSub do
  alias Phoenix.PubSub

  @topic "scenes"

  def subscribe do
    PubSub.subscribe(CeilingUI.PubSub, @topic)
  end

  def broadcast(event) do
    PubSub.broadcast(CeilingUI.PubSub, @topic, event)
  end
end
