defmodule CeilingUIWeb.PreviewLive.LinesComponent do
  use Phoenix.Component

  def render(assigns) do
    ~H"""
    <% offset = @line_width / 2 %>
    <svg
      width={@config.width * @grid_multiplier + offset * 2}
      height={@config.height * @grid_multiplier + offset * 2}
      class="grid"
    >
      <%= for line <- @config.layout.lines do %>
        <%= for segment <- line.segments do %>
          <%= if segment.orientation == "horizontal" do %>
            <line
              class="grid"
              x1={segment.x * @grid_multiplier + offset}
              y1={segment.y * @grid_multiplier + offset}
              x2={(segment.x + segment.length - 1) * @grid_multiplier + offset}
              y2={segment.y * @grid_multiplier + offset}
              style={"stroke-width:#{@line_width};"}
            />
          <% else %>
            <line
              class="grid"
              x1={segment.x * @grid_multiplier + offset}
              y1={segment.y * @grid_multiplier + offset}
              x2={segment.x * @grid_multiplier + offset}
              y2={(segment.y + segment.length - 1) * @grid_multiplier + offset}
              style={"stroke-width:#{@line_width};"}
            />
          <% end %>
        <% end %>
      <% end %>
    </svg>
    """
  end
end
