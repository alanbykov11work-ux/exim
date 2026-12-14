-- Production data step (EXIM workspace only; idempotent). Workflow transitions of the manager
-- (manager_review → sent_to_logistician, offers, agreement, shipment) accept only the workspace role
-- 'manager'; tenant_admin alone cannot move a request. Before the cutover every staff member could do
-- this as legacy 'admin', so every existing tenant_admin also gets 'manager' (capabilities kept «как есть»).
insert into public.workspace_memberships(workspace_id, user_id, role, client_company_id)
select m.workspace_id, m.user_id, 'manager', null
from public.workspace_memberships m
where m.workspace_id = 'e2000000-0000-4000-8000-000000000001'
  and m.role = 'tenant_admin' and m.status = 'active'
  and not exists (select 1 from public.workspace_memberships x
                  where x.workspace_id = m.workspace_id and x.user_id = m.user_id and x.role = 'manager');
