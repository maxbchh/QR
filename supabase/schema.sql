-- KьюарКод shared cloud state.
-- Uses the same Conductor Supabase project and its existing no-login public-client model.
-- Catalog/history/preferences are stored separately from all conductor_* tables.
create table if not exists public.kuarkod_state (
  id text primary key check (id = 'main'),
  products jsonb not null default '[]'::jsonb,
  history jsonb not null default '[]'::jsonb,
  prefs jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.kuarkod_state enable row level security;

drop policy if exists "Kyuarkod shared state access" on public.kuarkod_state;
create policy "Kyuarkod shared state access"
  on public.kuarkod_state for all to anon, authenticated
  using (true) with check (true);

grant select, insert, update, delete on public.kuarkod_state to anon, authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = 'kuarkod_state'
     ) then
    alter publication supabase_realtime add table public.kuarkod_state;
  end if;
end $$;
