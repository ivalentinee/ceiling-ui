defmodule CeilingUI.ScenesTest do
  use CeilingUIWeb.ConnCase

  alias CeilingUI.Contexts.Scenes
  alias CeilingUI.Services.LGBT50.Config
  alias CeilingUI.Test.Services.LGBT50.Transmitter, as: TestTransmitter

  @color_count 3

  setup do
    TestTransmitter.start_link(self())

    on_exit(fn ->
      pid = Process.whereis(TestTransmitter)
      if pid, do: Process.exit(pid, :kill)
    end)

    :ok
  end

  test "Loads scenes from files without errors", %{conn: conn} do
    Scenes.load_all()

    conn = get(conn, ~p"/api/scenes")
    assert response = json_response(conn, 200)
    assert Enum.count(response) == 1
  end

  test "Runs a scene", %{conn: conn} do
    Scenes.load_all()

    conn = post(conn, ~p"/api/scenes/run", %{"name" => "basic scene"})
    assert json_response(conn, 200) == %{"result" => "success"}

    assert {:ok, full_message} = TestTransmitter.wait_for_commit()

    messages = parse_messages(full_message)
    assert Enum.count(messages) == expected_message_count()

    [color | [line_number | [offset | fifth_line_r_values]]] =
      Enum.at(messages, 4 * @color_count)

    assert Enum.count(fifth_line_r_values) == line_led_count(4)
    assert color == ?r
    assert line_number == 4
    assert offset == 0
    assert Enum.slice(fifth_line_r_values, 47, 11) == for(_ <- 1..11, do: 0)
    assert Enum.slice(fifth_line_r_values, 58, 39) == for(_ <- 1..39, do: 20)

    assert {:ok, second_full_message} = TestTransmitter.wait_for_commit()

    messages = parse_messages(second_full_message)
    assert Enum.count(messages) == expected_message_count()

    [color | [line_number | [offset | fifth_line_b_values]]] =
      Enum.at(messages, 4 * @color_count + 2)

    assert Enum.count(fifth_line_b_values) == line_led_count(4)
    assert color == ?b
    assert line_number == 4
    assert offset == 0
    assert Enum.slice(fifth_line_b_values, 47, 11) == for(_ <- 1..11, do: 0)
    assert Enum.slice(fifth_line_b_values, 58, 39) == for(_ <- 1..39, do: 20)

    assert {:ok, _third_full_message} = TestTransmitter.wait_for_commit()

    post(conn, ~p"/api/scenes/stop")
  end

  test "Changes a scene", %{conn: conn} do
    Scenes.load_all()

    conn = post(conn, ~p"/api/scenes/run", %{"name" => "basic scene"})
    assert assert json_response(conn, 200) == %{"result" => "success"}
    assert {:ok, _first_full_message} = TestTransmitter.wait_for_commit()
    assert {:ok, _second_full_message} = TestTransmitter.wait_for_commit()
    assert {:ok, _third_full_message} = TestTransmitter.wait_for_commit()

    conn = post(conn, ~p"/api/scenes/run", %{"name" => "basic scene"})
    assert json_response(conn, 200) == %{"result" => "success"}
    assert {:ok, _first_changed_full_message} = TestTransmitter.wait_for_commit()
    assert {:ok, _second_changed_full_message} = TestTransmitter.wait_for_commit()
    assert {:ok, _third_changed_full_message} = TestTransmitter.wait_for_commit()

    post(conn, ~p"/api/scenes/stop")
  end

  defp parse_messages(full_message) when is_list(full_message) do
    full_message
    |> remove_separator()
    |> Enum.reverse()
    |> Enum.reject(&(&1 == ?]))
    |> Enum.reduce([[]], fn char, [message | messages] ->
      if char == ?[ do
        [[] | [message | messages]]
      else
        [[char | message] | messages]
      end
    end)
    |> Enum.reject(&(&1 == []))
  end

  defp expected_message_count do
    Enum.count(Config.get().layout.lines) * @color_count
  end

  defp line_led_count(line_index) do
    line = Enum.at(Config.get().layout.lines, line_index)

    line.segments
    |> Enum.map(& &1.length)
    |> Enum.reduce(&+/2)
  end

  defp remove_separator(value_list) when is_list(value_list) do
    Enum.filter(value_list, fn item -> item != ?, end)
  end
end
