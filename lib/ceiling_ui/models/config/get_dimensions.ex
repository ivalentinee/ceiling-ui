defmodule CeilingUI.Models.Config.GetDimensions do
  import Ecto.Changeset

  alias CeilingUI.Models.Config
  alias CeilingUI.Models.Config.Layout.Line

  def get_dimensions(%Ecto.Changeset{valid?: true, data: %Config{}} = changeset) do
    with {:ok, layout_changeset} <- fetch_change(changeset, :layout),
         {:ok, line_changesets} <- fetch_change(layout_changeset, :lines),
         true <- Enum.all?(line_changesets, fn line_changeset -> line_changeset.valid? end) do
      line_bottom_right_coordinates =
        Enum.map(line_changesets, &get_line_bottom_right_coordinates/1)

      bottom_right_coordinate = find_bottom_right_coordinate(line_bottom_right_coordinates)
      {x, y} = bottom_right_coordinate

      {x + 1, y + 1}
    else
      _ -> nil
    end
  end

  def get_dimensions(_), do: nil

  defp get_line_bottom_right_coordinates(%Ecto.Changeset{valid?: true, data: %Line{}} = changeset) do
    {:ok, segment_changesets} = fetch_change(changeset, :segments)

    valid_segment_changesets = Enum.filter(segment_changesets, & &1.valid?)

    segment_bottom_right_coordinates =
      Enum.map(valid_segment_changesets, fn segment_changeset ->
        {:ok, orientation} = fetch_change(segment_changeset, :orientation)
        {:ok, x} = fetch_change(segment_changeset, :x)
        {:ok, y} = fetch_change(segment_changeset, :y)
        {:ok, length} = fetch_change(segment_changeset, :length)

        case orientation do
          "vertical" -> {x, y + length - 1}
          "horizontal" -> {x + length - 1, y}
        end
      end)

    find_bottom_right_coordinate(segment_bottom_right_coordinates)
  end

  def find_bottom_right_coordinate(coordinates) when is_list(coordinates) do
    x_values = Enum.map(coordinates, fn {x, _} -> x end)
    y_values = Enum.map(coordinates, fn {_, y} -> y end)

    rightmost_coordinate = Enum.reduce(x_values, &max/2)
    bottommost_coordinate = Enum.reduce(y_values, &max/2)

    {rightmost_coordinate, bottommost_coordinate}
  end
end
