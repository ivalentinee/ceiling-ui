defmodule CeilingUIWeb.Live.Back do
  defmacro __using__(_) do
    quote do
      def handle_event("back", %{"href" => href}, socket) do
        {:noreply, push_navigate(socket, to: href)}
      end
    end
  end
end
