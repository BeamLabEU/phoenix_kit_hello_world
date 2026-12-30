defmodule PhoenixKitHelloWorld.AuditMigrationsReadCommentTest do
  use PhoenixKitHelloWorld.DataCase, async: true

  alias Mix.Tasks.PhoenixKitHelloWorld.AuditMigrations

  @table "phoenix_kit_audit_read_comment"

  test "an absent table is :no_table" do
    assert AuditMigrations.read_comment(@table, "public") == :no_table
  end

  test "a table without a comment is nil, one with a comment returns it" do
    Repo.query!("CREATE TABLE public.#{@table} (id integer)")
    assert AuditMigrations.read_comment(@table, "public") == nil

    Repo.query!("COMMENT ON TABLE public.#{@table} IS 'pkl_schema:2'")
    assert AuditMigrations.read_comment(@table, "public") == "pkl_schema:2"
  end

  test "a table of the same name in another schema is not found" do
    Repo.query!("CREATE TABLE public.#{@table} (id integer)")
    assert AuditMigrations.read_comment(@table, "pk_audit_absent") == :no_table
  end

  test "a view of that name is not a table" do
    Repo.query!("CREATE VIEW public.#{@table} AS SELECT 1 AS id")
    assert AuditMigrations.read_comment(@table, "public") == :no_table
  end
end
