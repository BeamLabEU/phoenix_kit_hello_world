defmodule PhoenixKitHelloWorld.ConsoleCountTest do
  use PhoenixKitHelloWorld.DataCase, async: false

  test "the demo-events item counts today's hello_world entries only" do
    before = PhoenixKitHelloWorld.console_demo_events_today()

    {:ok, _} = PhoenixKit.Activity.log("hello_world", "hello_world.demo_event", mode: "manual")
    {:ok, _} = PhoenixKit.Activity.log("other_module", "other.thing", mode: "manual")

    assert PhoenixKitHelloWorld.console_demo_events_today() == before + 1
  end
end
