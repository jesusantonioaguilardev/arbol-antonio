-- Ejecuta esto una vez en Supabase > SQL Editor
create table if not exists public.gifts (
  id uuid primary key default gen_random_uuid(),
  message text not null check (char_length(message) between 1 and 500),
  created_at timestamptz not null default now()
);
alter table public.gifts enable row level security;
revoke update, delete, truncate on public.gifts from anon, authenticated;

-- cuenta de regalos: lo único que el público puede saber
create or replace function public.gift_count() returns integer
language sql security definer set search_path = public stable
as $$ select count(*)::int from public.gifts $$;
revoke all on function public.gift_count() from public;
grant execute on function public.gift_count() to anon, authenticated;

-- cualquiera deja regalos, solo antes del 25 de dic (00:00 hora de Ciudad de México) y hasta 1000 en total
drop policy if exists "dejar regalos" on public.gifts;
create policy "dejar regalos" on public.gifts for insert to anon, authenticated
  with check (now() < timestamptz '2026-12-25 00:00:00-06' and public.gift_count() < 1000);

-- solo el usuario autenticado (tu cuenta) lee, y solo desde el 25
drop policy if exists "abrir regalos" on public.gifts;
create policy "abrir regalos" on public.gifts for select to authenticated
  using (now() >= timestamptz '2026-12-25 00:00:00-06');
-- no hay políticas de update ni delete: nadie puede modificar ni borrar regalos.
