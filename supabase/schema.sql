-- Run this script once in your Supabase Dashboard -> SQL Editor
-- Project: https://vmmyjyurfjwsrcjaoosx.supabase.co

-- 1. Separate version video catalog (Prep 6.0, Prep X, Prep XI)
create table if not exists public.fmge_videos (
  id text primary key,
  edition text not null default 'v6' check (edition in ('v6', 'vX', 'vXI')),
  subject_id text not null,
  chapter text not null default 'General',
  title text not null,
  faculty text not null default 'PrepLadder Faculty',
  duration_minutes integer not null default 40,
  video_url text not null,
  tags text[] not null default '{}',
  order_index integer not null default 0,
  created_at timestamptz not null default now()
);

-- 2. Study progress & SPARK flashcard cloud sync
create table if not exists public.fmge_study_sync (
  profile_id text primary key,
  selected_goal text not null default 'FMGE',
  selected_edition text not null default 'v6',
  mcq_attempts jsonb not null default '{}'::jsonb,
  completed_videos text[] not null default '{}',
  video_progress jsonb not null default '{}'::jsonb,
  spark_reviews jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Enable Row Level Security with publishable client access policies
alter table public.fmge_videos enable row level security;
alter table public.fmge_study_sync enable row level security;

drop policy if exists "Public read fmge_videos" on public.fmge_videos;
create policy "Public read fmge_videos"
  on public.fmge_videos for select
  using (true);

drop policy if exists "Public write fmge_videos" on public.fmge_videos;
create policy "Public write fmge_videos"
  on public.fmge_videos for all
  using (true)
  with check (true);

drop policy if exists "Public sync fmge_study_sync" on public.fmge_study_sync;
create policy "Public sync fmge_study_sync"
  on public.fmge_study_sync for all
  using (true)
  with check (true);

-- 3. Optional public storage bucket for uploaded Prep X / Prep XI videos
insert into storage.buckets (id, name, public)
values ('fmge-videos', 'fmge-videos', true)
on conflict (id) do nothing;
