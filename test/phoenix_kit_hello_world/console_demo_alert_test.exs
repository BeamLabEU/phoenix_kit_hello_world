defmodule PhoenixKitHelloWorld.ConsoleDemoAlertTest do
  use PhoenixKitHelloWorld.LiveCase

  import Ecto.Query, only: [from: 2]

  alias PhoenixKit.Activity.Entry
  alias PhoenixKitHelloWorld.Test.Repo
  alias PhoenixKit.ConsoleAgent.Items

  setup do
    on_exit(fn -> PhoenixKitHelloWorld.set_demo_alert(false) end)
    :ok
  end

  test "the demo alert item reads the setting the Overview buttons write" do
    :ok = PhoenixKitHelloWorld.set_demo_alert(false)
    assert {:ok, "No demo alert"} = PhoenixKitHelloWorld.console_demo_alert()

    :ok = PhoenixKitHelloWorld.set_demo_alert(true)
    assert {:warning, _} = PhoenixKitHelloWorld.console_demo_alert()
  end

  test "Raise and Clear on the Overview flip the item and log who did it", %{conn: conn} do
    :ok = PhoenixKitHelloWorld.set_demo_alert(false)
    scope = fake_scope(permissions: ["hello_world"])
    {:ok, view, _html} = live(put_test_scope(conn, scope), "/admin/hello-world")

    assert view |> element("#hello-demo-alert-raise") |> render_click() =~ "Demo alert raised"
    assert PhoenixKitHelloWorld.demo_alert_raised?()

    assert view |> element("#hello-demo-alert-clear") |> render_click() =~ "Demo alert cleared"
    refute PhoenixKitHelloWorld.demo_alert_raised?()

    actions =
      Repo.all(
        from(e in Entry,
          where: e.module == "hello_world" and e.actor_uuid == ^scope.user.uuid,
          select: e.action
        )
      )

    assert "hello_world.demo_alert_raised" in actions
    assert "hello_world.demo_alert_cleared" in actions
  end

  test "without the module permission the event changes nothing", %{conn: conn} do
    :ok = PhoenixKitHelloWorld.set_demo_alert(false)

    {:ok, view, _html} =
      live(put_test_scope(conn, fake_scope(permissions: [])), "/admin/hello-world")

    refute has_element?(view, "#hello-demo-alert-raise")
    assert render_click(view, "demo_alert", %{"raise" => "true"}) =~ "permission"
    refute PhoenixKitHelloWorld.demo_alert_raised?()
  end

  # Needs a core that reads `notify:` (after 3.13.0's console items).
  @tag :needs_unreleased_core
  test "core reads notify: :warning and puts it in the manifest" do
    item = Enum.find(PhoenixKitHelloWorld.console_items(), &(&1.key == "hello_world.demo_alert"))
    assert [read] = Items.normalize(item, PhoenixKitHelloWorld.module_key())
    assert read.notify == :warning
    link = %PhoenixKit.ConsoleAgent.Link{settings: %{"items" => %{read.key => true}}}
    assert [%{"notify" => "warning"}] = Items.manifest(link, [read])
  end
end
