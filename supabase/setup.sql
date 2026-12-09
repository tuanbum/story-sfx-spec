-- Live mobile preview for Story SFX Spec.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.

-- 1. One row per person's live preview. No direct table access; only the two functions below.
create table if not exists public.live_previews (
  id          text primary key check (id ~ '^[a-z0-9]{12,40}$'),
  secret_hash text not null,
  project     jsonb not null,
  updated_at  timestamptz not null default now()
);
alter table public.live_previews enable row level security;
revoke all on public.live_previews from anon, authenticated;

-- 2. Read a preview by its (unguessable) id.
create or replace function public.get_live_preview(p_id text)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('project', project, 'updated_at', updated_at)
  from public.live_previews where id = p_id
$$;

-- 3. Create or update a preview. Only the browser holding the secret can update it.
create or replace function public.save_live_preview(p_id text, p_secret text, p_project jsonb)
returns timestamptz language plpgsql security definer set search_path = public as $$
declare
  h text := encode(sha256(convert_to(p_secret, 'UTF8')), 'hex');
  t timestamptz;
begin
  if length(p_secret) < 24 then raise exception 'bad secret'; end if;
  insert into public.live_previews (id, secret_hash, project, updated_at)
  values (p_id, h, p_project, now())
  on conflict (id) do update set project = excluded.project, updated_at = now()
    where public.live_previews.secret_hash = h
  returning updated_at into t;
  if t is null then raise exception 'not allowed'; end if;
  return t;
end $$;

revoke all on function public.get_live_preview(text) from public;
revoke all on function public.save_live_preview(text, text, jsonb) from public;
grant execute on function public.get_live_preview(text) to anon, authenticated;
grant execute on function public.save_live_preview(text, text, jsonb) to anon, authenticated;

-- 4. Public bucket for the sound and image files (max 50 MB each, audio and images only).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('preview-files', 'preview-files', true, 52428800, array['audio/*', 'image/*'])
on conflict (id) do nothing;

drop policy if exists "preview files: anyone can upload" on storage.objects;
create policy "preview files: anyone can upload" on storage.objects
  for insert to anon, authenticated with check (bucket_id = 'preview-files');
