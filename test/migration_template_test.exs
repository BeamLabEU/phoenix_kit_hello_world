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
      # The reader is a one-line `do:`, so it ends at the next blank line.
      [body | _] = String.split(after_head, ~r/\n#?\n/, parts: 2)

      assert body =~ "ModuleChain.migrated_version_runtime("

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

  # The template is comments, so the compiler never checks the core API it calls.
  # While the core floor has no `ModuleChain`, every copy says which core it needs;
  # once the floor has it, the functions must exist and the note must go. A local
  # core (`PHOENIX_KIT_PATH`) may be newer than the floor, so the note may stay.
  @module_chain PhoenixKit.Migrations.ModuleChain
  @needs_newer_core ~r/needs a core\s+(# )?newer than 3\.14\.1/

  test "the template says it needs a newer core exactly while the floor lacks ModuleChain" do
    noted? = fn path -> File.read!(path) =~ @needs_newer_core end
    paths = ["lib/phoenix_kit_hello_world/migrations.ex", "README.md", "AGENTS.md"]

    if Code.ensure_loaded?(@module_chain) do
      for {name, arity} <- [migrated_version: 3, migrated_version_runtime: 3, version_comment: 3] do
        assert function_exported?(@module_chain, name, arity)
      end

      if is_nil(System.get_env("PHOENIX_KIT_PATH")) do
        assert Enum.filter(paths, noted?) == [],
               "the core floor has ModuleChain now: remove the \"needs a core newer than\" note"
      end
    else
      assert Enum.reject(paths, noted?) == []
    end
  end
end
