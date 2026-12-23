
grant insert on public.workspaces to authenticated;
revoke update on public.workspaces from authenticated;
grant update(name, updated_at) on public.workspaces to authenticated;

grant insert on public.workspace_members to authenticated;
revoke update, delete on public.workspace_members from authenticated;

revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
