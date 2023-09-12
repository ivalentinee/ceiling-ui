defmodule CeilingUI.Contexts.LGBT50 do
  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUI.Services.LGBT50.Config
  alias Phoenix.PubSub

  def config do
    Config.get()
  end

  def load_config(filename) do
    Config.load(filename)
  end

  def empty_frame do
    %CompiledFrame{lgbt_50_messages: [], lines: []}
  end

  def subscribe do
    PubSub.subscribe(CeilingUI.PubSub, "lgbt_50")
  end

  def broadcast(event) do
    PubSub.broadcast(CeilingUI.PubSub, "lgbt_50", event)
  end
end
