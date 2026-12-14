-- Wave 7: a self-registered client gets a workspace membership automatically.
-- Without this, a new client logs in to an empty cabinet (no membership → RLS hides everything).
-- Same rule as the production backfill (wave 6): workspace EXIM, one client company per client,
-- company id derived from the user id, so the trigger is idempotent and matches legacy rows.
create or replace function public.auto_client_membership()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ws constant uuid := 'e2000000-0000-4000-8000-000000000001';
  v_company uuid;
begin
  if coalesce(new.role, 'client') <> 'client' then return new; end if;
  if not exists (select 1 from public.tenant_workspaces where id = v_ws) then return new; end if;
  v_company := ('e3' || substr(md5(new.id::text), 3, 30))::uuid;
  insert into public.client_companies(id, workspace_id, name)
  values (v_company, v_ws, coalesce(nullif(btrim(new.company), ''), nullif(btrim(new.full_name), ''), new.email, 'Клиент'))
  on conflict do nothing;
  insert into public.workspace_memberships(workspace_id, user_id, role, client_company_id)
  values (v_ws, new.id, 'client', v_company)
  on conflict do nothing;
  return new;
end
$$;
revoke all on function public.auto_client_membership() from public, anon, authenticated;

drop trigger if exists trg_profiles_auto_client_membership on public.profiles;
create trigger trg_profiles_auto_client_membership
  after insert on public.profiles
  for each row execute function public.auto_client_membership();
