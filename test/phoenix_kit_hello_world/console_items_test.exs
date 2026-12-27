# The reader of `console_items/0` is the phoenix_kit_console package's site side
# (`PhoenixKitConsole.Agent.Items`), which is no dependency of this module: this file
# compiles its tests only when a local checkout is in the build
# (PHOENIX_KIT_CONSOLE_PATH, see test_helper.exs), and says so otherwise.
if Code.ensure_loaded?(PhoenixKitConsole.Agent.Items) do
  defmodule PhoenixKitHelloWorld.ConsoleItemsTest do
    use ExUnit.Case, async: true

    alias PhoenixKitConsole.Agent.Items

    describe "console_items/0" do
      test "the console package's reader keeps every item as declared" do
        items = PhoenixKitHelloWorld.console_items()
        assert [_ | _] = items

        for item <- items do
          assert String.starts_with?(item.key, PhoenixKitHelloWorld.module_key() <> ".")
          assert item.kind in Items.kinds()

          # normalize/2 drops an item it cannot read and silently replaces a value it
          # does not know (`every`, `sensitivity`, `measure`) with its default.
          assert [read] = Items.normalize(item, PhoenixKitHelloWorld.module_key())
          assert read.key == item.key
          assert read.kind == item.kind
          assert read.every == item.every
          assert read.sensitivity == item.sensitivity
          assert read.measure == Map.get(item, :measure, :gauge)
          assert read.unit == Map.get(item, :unit)

          assert item.priority in [:high, :normal, :low]

          assert {m, f} = item.collect
          assert function_exported?(m, f, 0)
        end

        assert items |> Enum.map(& &1.key) |> Enum.uniq() |> length() == length(items)
      end
    end
  end
else
  defmodule PhoenixKitHelloWorld.ConsoleItemsTest do
    use ExUnit.Case, async: true

    @tag :needs_phoenix_kit_console
    test "the console package's reader keeps every item as declared" do
      flunk("excluded without PHOENIX_KIT_CONSOLE_PATH")
    end
  end
end
