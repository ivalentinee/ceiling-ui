defmodule CeilingUIWeb.Components.LEDsComponent do
  use Phoenix.Component

  alias CeilingUI.Models.CompiledScene.CompiledFrame
  alias CeilingUI.Models.CompiledScene.Frame.Line, as: FrameLine
  alias CeilingUI.Models.CompiledScene.Frame.Line.LEDRGB
  alias CeilingUI.Models.Config.Layout.Line

  def render(assigns) do
    ~H"""
    <% offset = @line_width / 2 %>
    <div
      class="grid-container"
      style={"width: #{@config.width * @grid_multiplier + offset * 2}px; height: #{@config.height * @grid_multiplier + offset * 2}px;"}
    >
      <svg
        width={@config.width * @grid_multiplier + offset}
        height={@config.height * @grid_multiplier + offset}
        class="grid"
      >
        <%= for color <- colors(@frame) do %>
          <radialGradient id={"gradient_#{color}"}>
            <stop offset="0%" style={"stop-color: ##{color}; stop-opacity: 1.0"} />
            <stop offset="50%" style={"stop-color: ##{color}; stop-opacity: 0.5"} />
            <stop offset="100%" style={"stop-color: ##{color}; stop-opacity: 0.10"} />
          </radialGradient>
        <% end %>

        <%= for {line, line_index} <- Enum.with_index(@config.layout.lines) do %>
          <% frame_line = Enum.at(@frame.lines, line_index) %>
          <%= if frame_line do %>
            <g class="grid line">
              <%= for {segment, segment_index} <- Enum.with_index(line.segments) do %>
                <g class="grid segment">
                  <%= for led_index <- 0..(segment.length - 1) do %>
                    <%= if segment.orientation == "horizontal" do %>
                      <circle
                        cx={(segment.x + led_index) * @grid_multiplier + offset}
                        cy={segment.y * @grid_multiplier + offset}
                        r={@line_width / 2}
                        style={"fill:url(#gradient_#{hex_color(led_rgb(line, frame_line, segment_index, led_index))}"}
                      />
                    <% else %>
                      <circle
                        cx={segment.x * @grid_multiplier + offset}
                        cy={(segment.y + led_index) * @grid_multiplier + offset}
                        r={@line_width / 2}
                        style={"fill:url(#gradient_#{hex_color(led_rgb(line, frame_line, segment_index, led_index))}"}
                      />
                    <% end %>
                  <% end %>
                </g>
              <% end %>
            </g>
          <% end %>
        <% end %>
      </svg>
    </div>
    """
  end

  defp colors(%CompiledFrame{} = frame) do
    frame.lines
    |> Enum.flat_map(& &1.led_rgb)
    |> Enum.map(&hex_color/1)
    |> Enum.uniq()
    |> Enum.sort()
  end

  defp led_rgb(%Line{} = line, %FrameLine{} = frame_line, segment_index, led_index) do
    index = line_led_index(line, segment_index, led_index)
    Enum.at(frame_line.led_rgb, index) || %LEDRGB{r: 0, g: 0, b: 0}
  end

  defp line_led_index(%Line{} = line, segment_index, led_index) do
    prev_segment_length =
      line.segments
      |> Enum.take(segment_index)
      |> Enum.map(& &1.length)
      |> then(&[0 | &1])
      |> Enum.reduce(&+/2)

    prev_segment_length + led_index
  end

  defp hex_color(%LEDRGB{r: r, g: g, b: b}) do
    "#{value_to_color(r)}#{value_to_color(g)}#{value_to_color(b)}"
  end

  defp value_to_color(value) when is_integer(value) do
    String.pad_leading(Integer.to_string(value, 16), 2, "0")
  end
end
