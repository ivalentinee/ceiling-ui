defmodule CeilingUI.ScenesTest do
  use CeilingUIWeb.ConnCase

  alias CeilingUI.Contexts.Scenes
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

    second_line_second_chunk_r_message =
      Enum.at(messages, (vertical_message_chunk_count() + 1) * @color_count)

    assert Enum.count(second_line_second_chunk_r_message) == 50 + 3
    assert Enum.at(second_line_second_chunk_r_message, 0) == ?r
    assert Enum.at(second_line_second_chunk_r_message, 1) == 1
    assert Enum.at(second_line_second_chunk_r_message, 2) == 1
    assert Enum.slice(second_line_second_chunk_r_message, 3, 11) == for(_ <- 1..11, do: 0)
    assert Enum.slice(second_line_second_chunk_r_message, 14, 39) == for(_ <- 1..39, do: 20)

    assert {:ok, second_full_message} = TestTransmitter.wait_for_commit()

    messages = parse_messages(second_full_message)
    assert Enum.count(messages) == expected_message_count()

    second_line_second_chunk_b_message =
      Enum.at(messages, (vertical_message_chunk_count() + 1) * @color_count + 2)

    assert Enum.count(second_line_second_chunk_b_message) == 50 + 3
    assert Enum.at(second_line_second_chunk_b_message, 0) == ?b
    assert Enum.at(second_line_second_chunk_b_message, 1) == 1
    assert Enum.at(second_line_second_chunk_b_message, 2) == 1
    assert Enum.slice(second_line_second_chunk_b_message, 3, 11) == for(_ <- 1..11, do: 0)
    assert Enum.slice(second_line_second_chunk_b_message, 14, 39) == for(_ <- 1..39, do: 20)

    assert {:ok, _third_full_message} = TestTransmitter.wait_for_commit()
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
  end

  defp parse_messages(full_message) when is_list(full_message) do
    full_message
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
    expected_vertical_message_count =
      vertical_line_count() * vertical_message_chunk_count() * @color_count

    expected_horizontal_message_count =
      horizontal_line_count() * horizontal_message_chunk_count() * @color_count

    expected_vertical_message_count + expected_horizontal_message_count
  end

  defp vertical_message_chunk_count do
    ceil(vertical_line_led_count() / max_led_per_message())
  end

  defp horizontal_message_chunk_count do
    ceil(horizontal_line_led_count() / max_led_per_message())
  end

  defp vertical_line_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:vertical_line_count]

  defp horizontal_line_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:vertical_line_count]

  defp vertical_line_led_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:vertical_line_led_count]

  defp horizontal_line_led_count,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:horizontal_line_led_count]

  defp max_led_per_message,
    do: Application.get_env(:ceiling_ui, :lgbt_50)[:max_led_per_message]
end
