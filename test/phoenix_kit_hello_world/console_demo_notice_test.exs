defmodule PhoenixKitHelloWorld.ConsoleDemoNoticeTest do
  use PhoenixKitHelloWorld.LiveCase

  import Ecto.Query, only: [from: 2]

  alias PhoenixKit.Activity.Entry
  alias PhoenixKitHelloWorld.Test.Repo

  # Stands in for PhoenixKitConsole: tells the test what it was asked,
  # and answers what the test set.
  defmodule FakeAgent do
    def notify(key, opts), do: answer({:notify, key, opts})
    def resolve(key, opts), do: answer({:resolve, key, opts})

    defp answer(call) do
      {pid, reply} = :persistent_term.get({__MODULE__, :test})
      send(pid, call)
      reply
    end
  end

  setup do
    Application.put_env(:phoenix_kit_hello_world, :console_agent, FakeAgent)
    :persistent_term.put({FakeAgent, :test}, {self(), :ok})

    on_exit(fn ->
      Application.delete_env(:phoenix_kit_hello_world, :console_agent)
      :persistent_term.erase({FakeAgent, :test})
    end)
  end

  defp answer(reply), do: :persistent_term.put({FakeAgent, :test}, {self(), reply})

  defp actions(user_uuid) do
    Repo.all(
      from(e in Entry,
        where: e.module == "hello_world" and e.actor_uuid == ^user_uuid,
        select: {e.action, e.metadata}
      )
    )
  end

  test "Send demo notification calls notify/2 at the chosen level, and logs who did it", %{
    conn: conn
  } do
    scope = fake_scope(permissions: ["hello_world"])
    {:ok, view, _html} = live(put_test_scope(conn, scope), "/admin/hello-world")

    html = view |> form("#hello-demo-notice-form", %{"level" => "warning"}) |> render_submit()
    assert html =~ "Demo notification queued"

    assert_received {:notify, "hello_world.demo", opts}
    assert opts[:level] == :warning
    assert opts[:title] == "Demo service signed everyone out"

    assert view |> element("#hello-demo-notice-resolve") |> render_click() =~ "Resolved"
    assert_received {:resolve, "hello_world.demo", _}

    logged = actions(scope.user.uuid)
    assert {"hello_world.demo_notice_sent", %{"level" => "warning"}} in logged
    assert Enum.any?(logged, &match?({"hello_world.demo_notice_resolved", _}, &1))
  end

  test "what notify/2 refuses is said on the page, and nothing is logged", %{conn: conn} do
    scope = fake_scope(permissions: ["hello_world"])
    {:ok, view, _html} = live(put_test_scope(conn, scope), "/admin/hello-world")

    answer({:error, :not_shared})
    html = view |> form("#hello-demo-notice-form", %{"level" => "critical"}) |> render_submit()
    assert html =~ "switch them on in Settings"

    answer({:error, :not_linked})
    html = view |> form("#hello-demo-notice-form", %{"level" => "critical"}) |> render_submit()
    assert html =~ "linked to a console yet"

    assert actions(scope.user.uuid) == []
  end

  test "without the module permission the events send nothing", %{conn: conn} do
    {:ok, view, _html} =
      live(put_test_scope(conn, fake_scope(permissions: [])), "/admin/hello-world")

    refute has_element?(view, "#hello-demo-notice-send")
    assert render_submit(view, "demo_notice", %{"level" => "critical"}) =~ "permission"
    assert render_click(view, "demo_notice_resolve", %{}) =~ "permission"
    refute_received {:notify, _, _}
    refute_received {:resolve, _, _}
  end

  test "a level the page doesn't offer is ignored", %{conn: conn} do
    scope = fake_scope(permissions: ["hello_world"])
    {:ok, view, _html} = live(put_test_scope(conn, scope), "/admin/hello-world")

    render_submit(view, "demo_notice", %{"level" => "panic"})
    render_submit(view, "demo_notice", %{})

    refute_received {:notify, _, _}
    assert actions(scope.user.uuid) == []
    assert_raise FunctionClauseError, fn -> PhoenixKitHelloWorld.send_demo_notice(:panic) end
  end

  # An installed console that is broken inside must not read as "not installed".
  defmodule BrokenAgent do
    def notify(_key, _opts),
      do: raise(UndefinedFunctionError, module: Gone, function: :gone, arity: 0)
  end

  test "an undefined function inside the console package is not reported as a missing package" do
    Application.put_env(:phoenix_kit_hello_world, :console_agent, BrokenAgent)
    assert_raise UndefinedFunctionError, fn -> PhoenixKitHelloWorld.send_demo_notice(:info) end

    # A console without the function at all is.
    assert {:error, :console_not_installed} = PhoenixKitHelloWorld.resolve_demo_notice()
  end

  test "the console items carry no alert any more" do
    keys = Enum.map(PhoenixKitHelloWorld.console_items(), & &1.key)
    refute "hello_world.demo_alert" in keys
    refute Enum.any?(PhoenixKitHelloWorld.console_items(), &Map.has_key?(&1, :notify))
  end

  # The real site side lives in phoenix_kit_console, which is no dependency of
  # this module: these run with PHOENIX_KIT_CONSOLE_PATH (see test_helper.exs).
  @tag :needs_phoenix_kit_console
  test "against the real console package, an unlinked site says so" do
    Application.delete_env(:phoenix_kit_hello_world, :console_agent)
    assert {:error, :not_linked} = PhoenixKitHelloWorld.send_demo_notice(:critical)
    assert {:error, :not_linked} = PhoenixKitHelloWorld.resolve_demo_notice()
  end

  @tag :without_phoenix_kit_console
  test "without the console package, the demo says the package is missing" do
    Application.delete_env(:phoenix_kit_hello_world, :console_agent)
    assert {:error, :console_not_installed} = PhoenixKitHelloWorld.send_demo_notice(:warning)
    assert {:error, :console_not_installed} = PhoenixKitHelloWorld.resolve_demo_notice()
  end
end
