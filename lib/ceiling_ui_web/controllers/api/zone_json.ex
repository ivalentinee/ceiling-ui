defmodule CeilingUIWeb.API.ZoneJSON do
  def index(%{zones: zones}) when is_list(zones) do
    Enum.map(zones, fn zone ->
      %{name: zone.name}
    end)
  end

  def not_found(_) do
    %{result: :not_found}
  end

  def success(_) do
    %{result: :success}
  end
end
