-- Run this once in Supabase Dashboard > SQL Editor for Tulong Together.
-- Assumes public_schedules.id is UUID, as used by the website.

create table if not exists public.community_feedback (
  id uuid primary key default gen_random_uuid(),
  schedule_id uuid not null references public.public_schedules(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 80),
  rating smallint not null check (rating between 1 and 5),
  comment text not null check (char_length(comment) between 3 and 1000),
  created_at timestamptz not null default now()
);

alter table public.community_feedback enable row level security;
grant select on public.community_feedback to anon, authenticated;
grant insert on public.community_feedback to authenticated;

drop policy if exists "Anyone can read community feedback" on public.community_feedback;
create policy "Anyone can read community feedback"
on public.community_feedback for select
to anon, authenticated using (true);

drop policy if exists "Signed-in users can post their own feedback" on public.community_feedback;
create policy "Signed-in users can post their own feedback"
on public.community_feedback for insert
to authenticated with check (auth.uid() = user_id);