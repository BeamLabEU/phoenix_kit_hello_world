defmodule PhoenixKitHelloWorld.ConsoleCountTest do
  use PhoenixKitHelloWorld.DataCase, async: false

  alias PhoenixKit.Activity
  alias PhoenixKit.Activity.Entry

  test "the demo-events item counts today's demo events of this module only" do
    before = PhoenixKitHelloWorld.console_demo_events_today()

    {:ok, _} = Activity.log("hello_world", "hello_world.demo_event", mode: "manual")

    # Not counted: another module's entry, another action of this module, and a
    # demo event from before midnight UTC.
    {:ok, _} = Activity.log("other_module", "hello_world.demo_event", mode: "manual")
    {:ok, _} = Activity.log("hello_world", "hello_world.greeting_updated", mode: "manual")
    {:ok, old} = Activity.log("hello_world", "hello_world.demo_event", mode: "manual")

    {1, _} =
      Repo.update_all(from(e in Entry, where: e.uuid == ^old.uuid),
        set: [inserted_at: DateTime.add(DateTime.utc_now(), -2, :day)]
      )

    assert PhoenixKitHelloWorld.console_demo_events_today() == before + 1
  end

  describe "console_status/0" do
    # The console only ever sees an enabled module's items, so the status reports
    # something that varies while the module is on: recent demo activity.
    test "warns without a demo event in the last 24 hours and is ok after one" do
      Repo.delete_all(
        from(e in Entry,
          where: e.module == "hello_world" and e.action == "hello_world.demo_event"
        )
      )

      {:ok, old} = Activity.log("hello_world", "hello_world.demo_event", mode: "manual")

      {1, _} =
        Repo.update_all(from(e in Entry, where: e.uuid == ^old.uuid),
          set: [inserted_at: DateTime.add(DateTime.utc_now(), -25, :hour)]
        )

      # Another module's demo-named entry does not count either.
      {:ok, _} = Activity.log("other_module", "hello_world.demo_event", mode: "manual")

      assert {:warning, "No demo activity in the last 24 hours"} =
               PhoenixKitHelloWorld.console_status()

      {:ok, _} = Activity.log("hello_world", "hello_world.demo_event", mode: "manual")
      assert {:ok, "Demo activity in the last 24 hours"} = PhoenixKitHelloWorld.console_status()
    end
  end
end
