defmodule PhoenixKitHelloWorld.MigrationTemplateTest do
  @moduledoc """
  The coordinator template (commented out in `lib/phoenix_kit_hello_world/migrations.ex`,
  and its copy in the README) is what module authors copy. Its runtime version reader must
  raise on a failed read, never answer 0: a 0 for a populated table makes
  `mix phoenix_kit.update` write a V00→V01 migration whose `down` drops that table.
  Both copies read through core's `PhoenixKit.Migrations.ModuleChain`, which reads
  `pg_catalog` and raises on a failed read, rather than carrying their own reader.
  """
  use ExUnit.Case, async: true

  for path <- ["lib/phoenix_kit_hello_world/migrations.ex", "README.md"] do
    test "#{path}: migrated_version_runtime/1 has no rescue that answers 0" do
      source =
        unquote(path)
        |> File.read!()
        |> String.split("\n")
        |> Enum.map_join("\n", &String.replace(&1, ~r/^#   ?/, ""))

      [_, after_head] = String.split(source, "def migrated_version_runtime(opts", parts: 2)
      [body | _] = String.split(after_head, ~r/\n\s*end\n/, parts: 2)

      refute body =~ "rescue", "the runtime reader rescues:\n" <> body
      refute body =~ ~r/->\s*0\b/
    end

    test "#{path}: both readers go through core's ModuleChain, not information_schema" do
      source = File.read!(unquote(path))

      assert source =~ "ModuleChain.migrated_version_runtime(@version_table, opts, @marker)"
      assert source =~ "ModuleChain.migrated_version(@version_table, opts, @marker)"
      assert source =~ "ModuleChain.version_comment(@version_table, version"
      refute source =~ "information_schema.tables"
    end
  end
end
