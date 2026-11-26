-- Run ONCE in a new Supabase project's SQL Editor. No sample data included.
begin;
create table public.tierra_members (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','executive')),
  active boolean not null default true
);
create table public.tierra_records (
  id text primary key,
  form_key text not null check (form_key in ('s3','s4','s5','s6','s7','s8','s9','s10','s11')),
  property_id text not null,
  payload jsonb not null check (jsonb_typeof(payload)='object'),
  revision bigint not null default 1,
  created_by uuid not null,
  updated_by uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index tierra_property_unique on public.tierra_records(property_id) where form_key='s3';
create index tierra_property_lookup on public.tierra_records(property_id);
create table public.tierra_audit (
  event_id bigint generated always as identity primary key,
  record_id text not null, form_key text not null, property_id text not null,
  action text not null, actor uuid not null, event_at timestamptz not null default now()
);
alter table public.tierra_members enable row level security;
alter table public.tierra_records enable row level security;
alter table public.tierra_audit enable row level security;
revoke all on public.tierra_members, public.tierra_records, public.tierra_audit from public, anon, authenticated;
grant select on public.tierra_members, public.tierra_records, public.tierra_audit to authenticated;
create policy member_self on public.tierra_members for select to authenticated using (user_id = (select auth.uid()));
create policy record_team_read on public.tierra_records for select to authenticated using (exists(select 1 from public.tierra_members m where m.user_id=(select auth.uid()) and m.active));
create policy audit_admin_read on public.tierra_audit for select to authenticated using (exists(select 1 from public.tierra_members m where m.user_id=(select auth.uid()) and m.active and m.role='admin'));
-- Writes go through one transaction. Membership, version, links and delete rights checked on server.
create function public.tierra_commit(changes jsonb) returns void
language plpgsql security definer set search_path = '' as $$
declare u uuid := auth.uid(); member_role text; c jsonb; oldrow public.tierra_records%rowtype; rid text; k text; pid text; p jsonb; ver bigint; op text;
begin
  select role into member_role from public.tierra_members where user_id=u and active;
  if member_role is null then raise exception 'Active team membership required'; end if;
  if jsonb_typeof(changes) is distinct from 'array' or jsonb_array_length(changes) not between 1 and 2 then raise exception 'Invalid change batch'; end if;
  perform pg_catalog.pg_advisory_xact_lock(653209341::bigint);
  for c in select value from pg_catalog.jsonb_array_elements(changes) loop
    rid := c->>'id'; k := c->>'form_key'; pid := c->>'property_id'; p := c->'payload'; ver := (c->>'revision')::bigint; op := c->>'op';
    if rid is null or k is null or pid is null or ver is null or op is null or length(rid) not between 1 and 100 or length(pid) not between 1 and 100 or k not in ('s3','s4','s5','s6','s7','s8','s9','s10','s11') then raise exception 'Invalid record'; end if;
    select * into oldrow from public.tierra_records where id=rid;
    if found then
      if oldrow.revision <> ver or oldrow.form_key <> k or oldrow.property_id <> pid then raise exception 'Record changed by another user. Refresh and try again.'; end if;
    elsif ver <> 0 or op='delete' then raise exception 'Record no longer exists. Refresh and try again.';
    end if;
    if op='delete' then
      if member_role <> 'admin' then raise exception 'Only admins may delete'; end if;
      if k='s3' and exists(select 1 from public.tierra_records where property_id=pid and form_key<>'s3') then raise exception 'Delete linked records first'; end if;
      delete from public.tierra_records where id=rid;
    elsif op='save' then
      if jsonb_typeof(p) is distinct from 'object' or p->>'A' is distinct from pid or octet_length(p::text)>262144 then raise exception 'Invalid form payload'; end if;
      if k<>'s3' and not exists(select 1 from public.tierra_records where property_id=pid and form_key='s3') then raise exception 'Linked property does not exist'; end if;
      if ver=0 then
        insert into public.tierra_records(id,form_key,property_id,payload,created_by,updated_by) values(rid,k,pid,p,u,u);
      else
        update public.tierra_records set payload=p, revision=revision+1, updated_by=u, updated_at=now() where id=rid;
      end if;
    else raise exception 'Unknown operation'; end if;
    insert into public.tierra_audit(record_id,form_key,property_id,action,actor) values(rid,k,pid,case when op='delete' then 'delete' when ver=0 then 'create' else 'update' end,u);
  end loop;
end $$;
revoke all on function public.tierra_commit(jsonb) from public, anon, authenticated;
grant execute on function public.tierra_commit(jsonb) to authenticated;
commit;
-- AFTER creating Auth users in the dashboard, run separately with actual email addresses:
-- insert into public.tierra_members (user_id,role)
-- select id,'admin' from auth.users where email='actual-admin-email@example.com';
-- insert into public.tierra_members (user_id,role)
-- select id,'executive' from auth.users where email='actual-executive-email@example.com';
