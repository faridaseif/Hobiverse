-- M4/M2: push notifications, what each person wants to receive, and event
-- reminders. The rows in "notifications" are still created only by triggers;
-- a push is a copy of a row that was just created.
--
-- Changes no existing rows. Before running it, in the Supabase dashboard:
--   Database > Extensions: turn on pg_net and pg_cron.
-- After it, in Database > Vault, add two secrets. Without them no push is
-- sent and everything else works as before:
--   push_url     https://<project>.supabase.co/functions/v1/push
--   push_secret  a long random text, the same as the function's PUSH_SECRET
create extension if not exists pg_net;
create extension if not exists pg_cron;

-- entity_id is the event, actor_id is its organizer.
alter type notification_type add value if not exists 'event_reminder';

-- 1. What each person wants. No row means: everything, in English.
create table notification_settings (
  user_id uuid primary key references profiles on delete cascade,
  language text not null default 'en' check (language in ('en', 'ar')),
  messages boolean not null default true,
  offers boolean not null default true, -- offers and reviews
  community boolean not null default true, -- comments, likes and follows
  events boolean not null default true, -- RSVPs and reminders
  updated_at timestamptz not null default now()
);
alter table notification_settings enable row level security;
create policy "owner reads and writes" on notification_settings to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
revoke all on notification_settings from anon, authenticated;
grant select, insert, update on notification_settings to authenticated;
grant all on notification_settings to service_role;

-- 2. Reminders: a day before the event, once, to everyone who is going.
-- Someone who says "going" on the last day needs no reminder, and neither
-- does the organizer. (plpgsql, because a new enum value can't be used by
-- anything that is checked in the same transaction.)
alter table event_rsvps add column reminded_at timestamptz;

create function private.send_event_reminders() returns void
language plpgsql security definer set search_path = '' as $$
begin
  with due as (
    update public.event_rsvps r set reminded_at = now()
    from public.events e
    where e.id = r.event_id
      and r.reminded_at is null
      and e.starts_at > now()
      and e.starts_at <= now() + interval '24 hours'
      and r.created_at < e.starts_at - interval '24 hours'
      and r.user_id <> e.organizer_id
    returning r.user_id, e.organizer_id, e.id as event_id
  )
  insert into public.notifications (user_id, actor_id, type, entity_id)
  select user_id, organizer_id, 'event_reminder', event_id from due;
end $$;
revoke execute on function private.send_event_reminders() from public;

-- A new date means a new reminder.
create function private.reset_event_reminders() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.event_rsvps set reminded_at = null
  where event_id = new.id and reminded_at is not null;
  return null;
end $$;
revoke execute on function private.reset_event_reminders() from public;
create trigger reset_event_reminders after update of starts_at on events
  for each row when (old.starts_at is distinct from new.starts_at)
  execute function private.reset_event_reminders();

select cron.schedule('hobiverse-event-reminders', '*/15 * * * *',
  'select private.send_event_reminders()');

-- 3. Tells the "push" Edge Function about each new notification. It gets the
-- id only. A problem here never stops the message, like or offer itself.
create function private.send_push() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  push_url text;
  push_secret text;
begin
  if not exists (select 1 from public.device_tokens where user_id = new.user_id) then
    return null; -- no phone to send to
  end if;
  select decrypted_secret into push_url
    from vault.decrypted_secrets where name = 'push_url';
  select decrypted_secret into push_secret
    from vault.decrypted_secrets where name = 'push_secret';
  if push_url is null or push_secret is null then
    return null; -- push is not set up
  end if;
  perform net.http_post(
    url := push_url,
    headers := jsonb_build_object(
      'Content-Type', 'application/json', 'x-push-secret', push_secret),
    body := jsonb_build_object('notification_id', new.id)
  );
  return null;
exception when others then
  raise warning 'push was not sent: %', sqlstate;
  return null;
end $$;
revoke execute on function private.send_push() from public;
create trigger send_push after insert on notifications
  for each row execute function private.send_push();
