-- Грибна пора: онлайн-кімнати. Виконай один раз у Supabase: SQL Editor -> New query -> Run

create table if not exists public.rooms (
  code       text primary key check (code ~ '^[A-Z2-9]{5}$'),
  seed       integer not null,
  created_at timestamptz not null default now()
);

alter table public.rooms enable row level security;

drop policy if exists "rooms read"   on public.rooms;
drop policy if exists "rooms create" on public.rooms;

-- читати можна лише свіжі кімнати (до 12 годин)
create policy "rooms read" on public.rooms
  for select to anon, authenticated
  using (created_at > now() - interval '12 hours');

-- створювати кімнату може будь-хто з ключем гри
create policy "rooms create" on public.rooms
  for insert to anon, authenticated
  with check (true);

-- (необов'язково) прибирання старих кімнат
create or replace function public.cleanup_rooms() returns void
language sql security definer as $$
  delete from public.rooms where created_at < now() - interval '1 day';
$$;
