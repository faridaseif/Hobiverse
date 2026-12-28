-- M2/M3: storage for the AI features (translation, hobby finder, kit planner).
-- Only the "ai" Edge Function uses these; the app can't read or change them.
-- Adds two tables, two functions and four triggers. Changes no existing rows.

-- A translation is kept until its text changes or is deleted, so the same
-- post is paid for once and not once per reader.
create table translations (
  content_type text not null check (content_type in ('post', 'comment', 'listing', 'event')),
  content_id uuid not null,
  target_lang text not null check (target_lang in ('ar', 'en')),
  source_hash text not null, -- of the original; a different hash means it was edited
  texts jsonb not null, -- {"title": ..., "body": ...}
  created_at timestamptz not null default now(),
  primary key (content_type, content_id, target_lang)
);

-- How many AI requests each person made per day.
create table ai_usage (
  user_id uuid not null references profiles on delete cascade,
  day date not null default (now() at time zone 'utc')::date,
  kind text not null check (kind in ('translate', 'discover', 'plan')),
  used int not null default 0,
  primary key (user_id, day, kind)
);
create index on ai_usage (day);

alter table translations enable row level security;
alter table ai_usage enable row level security;
-- No policies and no grants: only the Edge Function's service role gets in.
revoke all on translations, ai_usage from anon, authenticated;
grant all on translations, ai_usage to service_role;

-- Counts one request. False when the person or the whole app reached the
-- day's limit; then nothing is counted.
create function take_ai_turn(for_user uuid, turn_kind text, user_limit int, app_limit int)
returns boolean language plpgsql set search_path = '' as $$
declare
  today date := (now() at time zone 'utc')::date;
  total bigint;
begin
  select coalesce(sum(used), 0) into total from public.ai_usage where day = today;
  if total >= app_limit then return false; end if;
  insert into public.ai_usage as u (user_id, day, kind, used)
  values (for_user, today, turn_kind, 1)
  on conflict (user_id, day, kind) do update set used = u.used + 1
    where u.used < user_limit;
  return found;
end $$;
revoke execute on function take_ai_turn(uuid, text, int, int) from public, anon, authenticated;
grant execute on function take_ai_turn(uuid, text, int, int) to service_role;

-- Deleting a post, comment, listing or event deletes its translations.
create function private.drop_translations() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.translations
  where content_type = tg_argv[0] and content_id = old.id;
  return null;
end $$;
revoke execute on function private.drop_translations() from public;

create trigger drop_translations after delete on posts
  for each row execute function private.drop_translations('post');
create trigger drop_translations after delete on comments
  for each row execute function private.drop_translations('comment');
create trigger drop_translations after delete on listings
  for each row execute function private.drop_translations('listing');
create trigger drop_translations after delete on events
  for each row execute function private.drop_translations('event');
