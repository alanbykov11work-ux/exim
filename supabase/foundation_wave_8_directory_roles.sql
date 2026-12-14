-- Wave 8: workspace_directory also returns every active workspace role of a person (roles text[]).
-- The logistician picker in the request card must offer only members whose workspace role is
-- 'logistician' — assign_logist refuses anyone else — while legacy profiles.role says only admin/manager/logist.
drop function if exists public.workspace_directory(uuid);
create or replace function public.workspace_directory(p_workspace_id uuid)
returns table (id uuid, full_name text, role text, client_company_id uuid, email text, roles text[])
language sql
security definer
set search_path = ''
stable
as $function$
  with actor as (
    select
      public.is_workspace_member(p_workspace_id) as is_member,
      public.is_workspace_staff_user(p_workspace_id, auth.uid()) as is_staff
  ),
  visible as (
    select membership.user_id, membership.role, membership.client_company_id
    from public.workspace_memberships membership
    cross join actor
    where membership.workspace_id = p_workspace_id
      and membership.status = 'active'
      and actor.is_member
      and (
        actor.is_staff
        or membership.role in ('manager', 'logistician', 'tenant_admin')
        or membership.user_id = auth.uid()
      )
  )
  select distinct on (profile.id)
    profile.id,
    profile.full_name,
    visible.role,
    visible.client_company_id,
    case when actor.is_staff or profile.id = auth.uid() then profile.email end,
    (select array_agg(v2.role order by v2.role) from visible v2 where v2.user_id = profile.id)
  from visible
  join public.profiles profile on profile.id = visible.user_id
  cross join actor
  order by profile.id,
    array_position(array['tenant_admin', 'manager', 'logistician', 'client'], visible.role)
$function$;
revoke all on function public.workspace_directory(uuid) from public, anon;
grant execute on function public.workspace_directory(uuid) to authenticated;
