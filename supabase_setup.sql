-- Non-destructive 100% idempotent setup for first_career_tracker
create table if not exists public.first_career_tracker (
  id text primary key,
  status text not null default 'todo' check (status in ('todo', 'doing', 'done')),
  note text not null default '',
  updated_by text not null default '',
  updated_at timestamptz not null default now()
);

alter table public.first_career_tracker enable row level security;

do $$
begin
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'first_career_tracker' and policyname = 'first_career_public_read') then
    create policy first_career_public_read on public.first_career_tracker for select to anon, authenticated using (true);
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'first_career_tracker' and policyname = 'first_career_public_insert') then
    create policy first_career_public_insert on public.first_career_tracker for insert to anon, authenticated with check (true);
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'first_career_tracker' and policyname = 'first_career_public_update') then
    create policy first_career_public_update on public.first_career_tracker for update to anon, authenticated using (true) with check (true);
  end if;
end $$;

grant select, insert, update on public.first_career_tracker to anon, authenticated;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'first_career_tracker'
  ) then
    alter publication supabase_realtime add table public.first_career_tracker;
  end if;
end $$;

insert into public.first_career_tracker (id, status, note, updated_by) values
  ('step1',     'done',  '표지~8장·붙임 전체 기본틀 작성 및 교차검수 완료', '배세현 P'),
  ('step2',     'doing', '글자체·크기 통일 및 한글 틀 재정비 진행', '문형주 P'),
  ('part_lim',  'todo',  '', ''),
  ('part_bae',  'todo',  '', ''),
  ('part_jwa',  'todo',  '', ''),
  ('part_moon', 'todo',  '', ''),
  ('part_baek', 'todo',  '', ''),
  ('req_data',  'todo',  '', ''),
  ('step4',     'todo',  '', ''),
  ('review1',   'todo',  '', ''),
  ('review2',   'todo',  '', ''),
  ('final',     'todo',  '', '')
on conflict (id) do nothing;
