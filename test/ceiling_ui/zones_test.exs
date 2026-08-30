defmodule CeilingUI.ZonesTest do
  use CeilingUIWeb.ConnCase

  alias CeilingUI.Scenes.Storage, as: SceneStorage
  alias CeilingUI.Test.LGBT50.Transmitter, as: TestTransmitter

  @color_count 3

  setup do
    TestTransmitter.set_receiver(self())

    :ok
  end

  test "Runs a scene in a zone", %{conn: conn} do
    SceneStorage.load_all()

    zone_name = "zone-1"
    conn = post(conn, ~p"/api/zones/run", %{"zone" => zone_name, "scene" => "basic scene"})
    assert json_response(conn, 200) == %{"result" => "success"}

    assert {:ok, full_message_1} = TestTransmitter.wait_for_commit()
    messages = parse_messages(full_message_1)
    assert Enum.count(messages) == expected_message_count(zone_name)
    second_line_r_values = get_values_by_line_and_color(messages, ?1, ?r)
    second_line_g_values = get_values_by_line_and_color(messages, ?1, ?g)
    second_line_b_values = get_values_by_line_and_color(messages, ?1, ?b)
    assert 0x14 == Enum.at(second_line_r_values, 0)
    assert 0x00 == Enum.at(second_line_r_values, 20)
    assert 0x14 == Enum.at(second_line_g_values, 20)
    assert 0x00 == Enum.at(second_line_r_values, 49)
    assert 0x14 == Enum.at(second_line_b_values, 49)

    assert {:ok, full_message_2} = TestTransmitter.wait_for_commit()
    messages = parse_messages(full_message_2)
    assert Enum.count(messages) == expected_message_count(zone_name)
    second_line_r_values = get_values_by_line_and_color(messages, ?1, ?r)
    assert 0x00 == Enum.at(second_line_r_values, 0)

    assert post(conn, ~p"/api/zones/stop", %{"zone" => zone_name})
  end

  # test "Changes a scene", %{conn: conn} do
  #   Scenes.load_all()

  #   conn = post(conn, ~p"/api/scenes/run", %{"name" => "basic scene"})
  #   assert assert json_response(conn, 200) == %{"result" => "success"}
  #   assert {:ok, _first_full_message} = TestTransmitter.wait_for_commit()
  #   assert {:ok, _second_full_message} = TestTransmitter.wait_for_commit()
  #   assert {:ok, _third_full_message} = TestTransmitter.wait_for_commit()

  #   conn = post(conn, ~p"/api/scenes/run", %{"name" => "basic scene"})
  #   assert json_response(conn, 200) == %{"result" => "success"}
  #   assert {:ok, _first_changed_full_message} = TestTransmitter.wait_for_commit()
  #   assert {:ok, _second_changed_full_message} = TestTransmitter.wait_for_commit()
  #   assert {:ok, _third_changed_full_message} = TestTransmitter.wait_for_commit()

  #   post(conn, ~p"/api/scenes/stop")
  # end

  test "Does not run an unknown scene", %{conn: conn} do
    SceneStorage.load_all()

    zone_name = "zone-1"
    conn = post(conn, ~p"/api/zones/run", %{"zone" => zone_name, "scene" => "unknown scene"})
    assert json_response(conn, 404) == %{"result" => "not_found"}
  end

  defp parse_messages(full_message) when is_list(full_message) do
    full_message
    |> Enum.reverse()
    |> Enum.reduce([[]], fn char, [message | messages] ->
      case char do
        ?[ -> [[] | [message | messages]]
        ?] -> [message | messages]
        _ -> [[char | message] | messages]
      end
    end)
    |> Enum.reject(&(&1 == []))
  end

  defp expected_message_count(zone_name) when is_binary(zone_name) do
    zone =
      Enum.find(Application.get_env(:ceiling_ui, :config).layout.zones, &(&1.name == zone_name))

    Enum.count(zone.lines) * @color_count
  end

  defp get_values_by_line_and_color(messages, line_number, color) do
    Enum.find_value(messages, fn message ->
      [message_color, _, message_line_number, _, _offset, _ | values] = message

      line_number == message_line_number && color == message_color &&
        line_charlist_to_values(values)
    end)
  end

  defp line_charlist_to_values(line_values_charlist) do
    line_values_charlist
    |> to_string()
    |> String.split(",")
    |> Enum.map(&String.to_integer(&1, 10))
  end
end
