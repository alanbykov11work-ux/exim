-- Production data step (EXIM workspace only; idempotent). Mapping «как есть» made every legacy staff
-- member tenant_admin; a quote request can be assigned only to a 'logistician', so without this step
-- no request could move past «new». Every existing staff member also becomes a logistician;
-- the admin narrows roles later in «Команда».
insert into public.workspace_memberships(workspace_id, user_id, role, client_company_id)
select m.workspace_id, m.user_id, 'logistician', null
from public.workspace_memberships m
where m.workspace_id = 'e2000000-0000-4000-8000-000000000001'
  and m.role = 'tenant_admin' and m.status = 'active'
  and not exists (select 1 from public.workspace_memberships l
                  where l.workspace_id = m.workspace_id and l.user_id = m.user_id and l.role = 'logistician');
