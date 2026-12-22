defmodule PhoenixKitHelloWorld.ConsoleAndAutomationTest do
  use ExUnit.Case, async: true

  # The two duck-typed catalogs core and Automation read by name. Their contracts are
  # core's `PhoenixKit.ConsoleAgent.Items` and Automation's `PhoenixKitAutomation.Node`
  # moduledocs; neither package is a dependency, so these tests check the shape both read.

  describe "console_items/0" do
    test "every key starts with the module key and a dot, and the kinds are ones a console draws" do
      items = PhoenixKitHelloWorld.console_items()
      assert items != []

      for item <- items do
        assert String.starts_with?(item.key, "hello_world.")
        assert item.kind in [:stat, :status, :key_values, :series, :table]
        assert is_binary(item.title)
        assert item.sensitivity in [:ops, :business]
        assert item.priority in [:high, :normal, :low]
        assert {m, f} = item.collect
        assert function_exported?(m, f, 0)
      end

      assert items |> Enum.map(& &1.key) |> Enum.uniq() |> length() == length(items)
    end

    test "the status collector answers a state and a text whatever the module's state" do
      assert {state, text} = PhoenixKitHelloWorld.console_status()
      assert state in [:ok, :warning]
      assert is_binary(text)
    end
  end

  describe "automation_nodes/0" do
    test "one action node under the module's key, its run function exported with arity 3" do
      assert [node] = PhoenixKitHelloWorld.automation_nodes()
      assert node.key == "hello_world.greet"
      assert node.kind == :action
      assert {m, f} = node.run
      assert function_exported?(m, f, 3)
      assert Enum.all?(node.settings, &(is_binary(&1.key) and is_binary(&1.label)))
    end

    test "the node greets by the filled-in name and fails for good on an empty one" do
      assert {:ok, %{"greeting" => "Hello, Ada!"}} =
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => " Ada "}, %{})

      assert {:error, {:fatal, _}} =
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => "  "}, %{})

      assert {:error, {:fatal, _}} = PhoenixKitHelloWorld.automation_greet(%{}, %{}, %{})
    end
  end
end
