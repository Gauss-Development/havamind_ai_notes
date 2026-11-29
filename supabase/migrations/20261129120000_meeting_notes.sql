-- Meeting notes: the AI detects the meeting type and returns a flexible summary
-- (summary, takeaways, topics, type-specific blocks). Additive only — legacy
-- startup-analysis columns stay for old notes and old app builds.

alter table public.audio_notes
  add column if not exists meeting_type text;

alter table public.audio_notes
  drop constraint if exists audio_notes_meeting_type_check;
alter table public.audio_notes
  add constraint audio_notes_meeting_type_check
  check (meeting_type is null
    or meeting_type in ('work_meeting', 'pitch', 'client_meeting', 'other'));

comment on column public.audio_notes.meeting_type is
  'AI-detected (user-changeable) meeting type; null for legacy startup-analysis notes.';

alter table public.startup_analyses
  add column if not exists meeting_summary jsonb;

comment on column public.startup_analyses.meeting_summary is
  '{meeting_type,title,summary,takeaways[],topics[{title,points[]}],blocks[{title,items[]}]}; null for legacy notes.';
