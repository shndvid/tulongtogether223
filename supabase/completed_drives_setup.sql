-- Run once in Supabase Dashboard > SQL Editor for Tulong Together.
-- Adds an explicit completion marker so only activities marked complete
-- by an administrator appear in the community feedback selector.

alter table public.public_schedules
  add column if not exists completed_at timestamptz;

grant update on public.public_schedules to authenticated;

drop policy if exists "Admins can update schedule completion" on public.public_schedules;
create policy "Admins can update schedule completion"
on public.public_schedules
for update
to authenticated
using (
  exists (
    select 1 from public.profiles
    where profiles.id = auth.uid()
      and profiles.role = 'admin'
  )
)
with check (
  exists (
    select 1 from public.profiles
    where profiles.id = auth.uid()
      and profiles.role = 'admin'
  )
);
