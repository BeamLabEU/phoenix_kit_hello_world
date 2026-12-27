defmodule PhoenixKitHelloWorld.ConsoleAndAutomationTest do
  use ExUnit.Case, async: true

  # The duck-typed catalog Automation reads by name. Automation is not a dependency:
  # its node test checks the fields `PhoenixKitAutomation.Node` reads, by that
  # moduledoc. The console items' reader is in `console_items_test.exs`.

  describe "automation_nodes/0" do
    test "one action node under the module's key, its run function exported with arity 3" do
      assert [node] = PhoenixKitHelloWorld.automation_nodes()
      assert node.key == "hello_world.greet"
      assert node.kind == :action
      assert {m, f} = node.run
      assert function_exported?(m, f, 3)
      assert Enum.all?(node.settings, &(is_binary(&1.key) and is_binary(&1.label)))

      # What Automation's `Node.from_map/2` rejects or silently rewrites.
      assert node.key =~ ~r/^[a-z0-9_]+(\.[a-z0-9_]+)+$/
      assert is_binary(node.name)
      assert node.output in [:put, :replace]

      field_types =
        ~w(string text template number integer boolean select multiselect json path conditions keyvalue list cron)a

      assert Enum.all?(node.settings, &(&1.type in field_types))
    end

    test "the declared sample is what the run function answers" do
      assert [node] = PhoenixKitHelloWorld.automation_nodes()

      assert {:ok, node.sample} ==
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => "Ada"}, %{})
    end

    # A setting that is one placeholder keeps the item value's type.
    test "a number is greeted, a map or a list fails for good instead of raising" do
      assert {:ok, %{"greeting" => "Hello, 7!"}} =
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => 7}, %{})

      assert {:error, {:fatal, "Name must be text"}} =
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => %{"first" => "Ada"}}, %{})

      assert {:error, {:fatal, "Name must be text"}} =
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => ["Ada", "Bob"]}, %{})

      assert {:error, {:fatal, "Name is empty"}} =
               PhoenixKitHelloWorld.automation_greet(%{}, %{"name" => nil}, %{})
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
