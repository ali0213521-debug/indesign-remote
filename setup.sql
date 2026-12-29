create table members(id uuid primary key references auth.users on delete cascade, name text not null);
create table agents(id uuid primary key, owner uuid not null default auth.uid() references members(id),
 host text, versions text[], scripts text[], running boolean, last_seen timestamptz default now());
create table jobs(id bigint generated always as identity primary key, agent uuid not null references agents on delete cascade,
 owner uuid not null default auth.uid(), script text not null, version text not null,
 status text not null default 'pending', result text, created timestamptz not null default now());
create function is_member() returns boolean language sql security definer set search_path=public
 as $$ select exists(select 1 from members where id=auth.uid()) $$;
alter table members enable row level security;
alter table agents enable row level security;
alter table jobs enable row level security;
create policy m on members for select using (is_member());
create policy ar on agents for select using (is_member());
create policy ai on agents for insert with check (owner=auth.uid() and is_member());
create policy au on agents for update using (owner=auth.uid()) with check (owner=auth.uid());
create policy jr on jobs for select using (owner=auth.uid());
create policy ji on jobs for insert with check (owner=auth.uid() and exists(select 1 from agents a where a.id=agent and a.owner=auth.uid()));
create policy ju on jobs for update using (owner=auth.uid()) with check (owner=auth.uid()
 and exists(select 1 from agents a where a.id=agent and a.owner=auth.uid()));
grant select on members to authenticated;
grant select,insert,update on agents,jobs to authenticated;
