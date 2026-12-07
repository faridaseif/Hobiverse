-- All remaining tables for M1-M4, plus RLS for the tables in the init migration.
-- Enum values MUST match lib/core/constants/enums.dart.
--
-- Contents: 1 enums, 2 fixes to init tables, 3 marketplace (M1), 4 community + events (M2),
--           5 discovery (M3), 6 chat + notifications (M4), 7 functions and triggers,
--           8 grants, 9 RLS policies, 10 storage, 11 realtime

-- ---------------------------------------------------------------------------
-- 1. Enums
-- ---------------------------------------------------------------------------
create type swap_offer_status as enum ('pending', 'accepted', 'declined', 'cancelled');
create type notification_type as enum
  ('message', 'swap_offer', 'comment', 'like', 'follow', 'rsvp', 'review');
create type report_target as enum ('listing', 'post', 'comment', 'event', 'profile', 'message');
create type report_reason as enum ('spam', 'scam', 'inappropriate', 'harassment', 'other');
create type report_status as enum ('open', 'resolved', 'dismissed');
create type device_platform as enum ('android', 'ios');

-- ---------------------------------------------------------------------------
-- 2. Fixes to the init tables
-- ---------------------------------------------------------------------------
-- Every signed-in user can read profiles, so never store an exact home location.
-- numeric(5,2) rounds coordinates to about 1 km on write.
alter table profiles
  alter column lat type numeric(5, 2),
  alter column lng type numeric(5, 2);

create index on profiles (governorate_id);
create index on user_hobbies (hobby_id);

-- ---------------------------------------------------------------------------
-- 3. Marketplace (M1)
-- ---------------------------------------------------------------------------
create table listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references profiles on delete cascade,
  hobby_id uuid not null references hobbies,
  type listing_type not null,
  condition listing_condition not null,
  status listing_status not null default 'active',
  title text not null check (char_length(title) between 1 and 120),
  description text not null default '' check (char_length(description) <= 4000),
  price numeric(10, 2), -- EGP
  swap_for text check (char_length(swap_for) <= 500), -- what the seller wants in return
  governorate_id int not null references governorates,
  lat numeric(5, 2), -- rounded to about 1 km, like profiles
  lng numeric(5, 2),
  created_at timestamptz not null default now(),
  -- Giveaways cost 0, so a "price <= budget" filter includes them. Swaps have no price.
  constraint price_matches_type check (
    case type
      when 'sell' then price is not null and price > 0
      when 'giveaway' then price is not null and price = 0
      when 'swap' then price is null
    end
  )
);
create index on listings (seller_id);
create index on listings (status, created_at desc);
create index on listings (hobby_id, status, created_at desc);
create index on listings (governorate_id, status, created_at desc);

create table listing_images (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references listings on delete cascade,
  path text not null, -- object path in the listing-images bucket
  position smallint not null default 0,
  created_at timestamptz not null default now()
);
create index on listing_images (listing_id, position);

create table swap_offers (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references listings on delete cascade,
  offerer_id uuid not null references profiles on delete cascade,
  offered_listing_id uuid references listings on delete cascade,
  message text check (char_length(message) <= 1000),
  status swap_offer_status not null default 'pending',
  created_at timestamptz not null default now(),
  check (offered_listing_id is not null or message is not null),
  check (offered_listing_id <> listing_id)
);
create index on swap_offers (listing_id);
create index on swap_offers (offerer_id);
create index on swap_offers (offered_listing_id);
-- One open offer per person per listing.
create unique index swap_offers_one_pending on swap_offers (listing_id, offerer_id)
  where status = 'pending';

create table saved_listings (
  user_id uuid not null references profiles on delete cascade,
  listing_id uuid not null references listings on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, listing_id)
);
create index on saved_listings (listing_id);

create table reviews (
  id uuid primary key default gen_random_uuid(),
  reviewer_id uuid not null references profiles on delete cascade,
  reviewee_id uuid not null references profiles on delete cascade,
  listing_id uuid references listings on delete set null, -- the review outlives the listing
  rating smallint not null check (rating between 1 and 5),
  comment text check (char_length(comment) <= 1000),
  created_at timestamptz not null default now(),
  check (reviewer_id <> reviewee_id),
  unique (reviewer_id, reviewee_id, listing_id)
);
create index on reviews (reviewee_id, created_at desc);
create index on reviews (listing_id);

-- ---------------------------------------------------------------------------
-- 4. Community and events (M2)
-- ---------------------------------------------------------------------------
create table posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references profiles on delete cascade,
  hobby_id uuid not null references hobbies,
  type post_type not null default 'discussion',
  title text check (char_length(title) <= 200),
  body text not null check (char_length(body) between 1 and 5000),
  created_at timestamptz not null default now()
);
create index on posts (created_at desc);
create index on posts (hobby_id, created_at desc);
create index on posts (author_id, created_at desc);

create table post_images (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references posts on delete cascade,
  path text not null, -- object path in the post-images bucket
  position smallint not null default 0,
  created_at timestamptz not null default now()
);
create index on post_images (post_id, position);

create table comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references posts on delete cascade,
  author_id uuid not null references profiles on delete cascade,
  parent_id uuid references comments on delete cascade, -- one level of replies only
  body text not null check (char_length(body) between 1 and 2000),
  is_best_answer boolean not null default false, -- set only through mark_best_answer()
  created_at timestamptz not null default now()
);
create index on comments (post_id, created_at);
create index on comments (parent_id);
create unique index comments_one_best_answer on comments (post_id) where is_best_answer;
create index on comments (author_id);

create table post_likes (
  post_id uuid not null references posts on delete cascade,
  user_id uuid not null references profiles on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);
create index on post_likes (user_id);

create table follows (
  follower_id uuid not null references profiles on delete cascade,
  followee_id uuid not null references profiles on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, followee_id),
  check (follower_id <> followee_id)
);
create index on follows (followee_id);

create table events (
  id uuid primary key default gen_random_uuid(),
  organizer_id uuid not null references profiles on delete cascade,
  hobby_id uuid not null references hobbies,
  type event_type not null,
  title text not null check (char_length(title) between 1 and 120),
  description text not null default '' check (char_length(description) <= 4000),
  image_path text, -- object path in the post-images bucket
  governorate_id int not null references governorates,
  venue text not null check (char_length(venue) between 1 and 300),
  lat double precision, -- exact: an event venue is meant to be found
  lng double precision,
  starts_at timestamptz not null,
  ends_at timestamptz,
  capacity int check (capacity > 0), -- null = unlimited
  price numeric(10, 2) not null default 0 check (price >= 0), -- EGP, 0 = free
  created_at timestamptz not null default now(),
  check (ends_at > starts_at)
);
create index on events (organizer_id);
create index on events (starts_at);
create index on events (hobby_id, starts_at);
create index on events (governorate_id, starts_at);

-- A row means "going". Cancelling deletes the row.
create table event_rsvps (
  event_id uuid not null references events on delete cascade,
  user_id uuid not null references profiles on delete cascade,
  created_at timestamptz not null default now(),
  primary key (event_id, user_id)
);
create index on event_rsvps (user_id);

-- target_id has no foreign key, so a report survives the deletion of what it reports.
create table reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references profiles on delete cascade,
  target_type report_target not null,
  target_id uuid not null,
  reason report_reason not null,
  details text check (char_length(details) <= 1000),
  status report_status not null default 'open',
  created_at timestamptz not null default now(),
  unique (reporter_id, target_type, target_id)
);
create index on reports (status, created_at);

-- ---------------------------------------------------------------------------
-- 5. Discovery (M3)
-- ---------------------------------------------------------------------------
create table hobby_guides (
  id uuid primary key default gen_random_uuid(),
  hobby_id uuid not null references hobbies on delete cascade,
  title_en text not null,
  title_ar text not null,
  body_en text not null, -- Markdown
  body_ar text not null,
  -- What a beginner needs: [{"name_en", "name_ar", "est_price", "essential"}]
  starter_items jsonb not null default '[]' check (jsonb_typeof(starter_items) = 'array'),
  position smallint not null default 0,
  created_at timestamptz not null default now()
);
create index on hobby_guides (hobby_id, position);

-- ---------------------------------------------------------------------------
-- 6. Chat and notifications (M4)
-- ---------------------------------------------------------------------------
-- One conversation per pair of users per listing (or per pair when there is no listing).
-- Created only through open_conversation().
create table conversations (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid references listings on delete set null,
  last_message_at timestamptz,
  created_at timestamptz not null default now()
);
create index on conversations (listing_id);

create table conversation_members (
  conversation_id uuid not null references conversations on delete cascade,
  user_id uuid not null references profiles on delete cascade,
  last_read_at timestamptz,
  created_at timestamptz not null default now(),
  primary key (conversation_id, user_id)
);
create index on conversation_members (user_id);

create table messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references conversations on delete cascade,
  sender_id uuid not null references profiles on delete cascade,
  body text check (char_length(body) between 1 and 4000),
  image_path text, -- object path in the chat-images bucket
  created_at timestamptz not null default now(),
  check (body is not null or image_path is not null)
);
create index on messages (conversation_id, created_at desc);
create index on messages (sender_id);

-- Written only by the triggers in section 7, never by the app.
-- No text column: the app builds the text from type + actor, in the reader's language.
create table notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade, -- who receives it
  actor_id uuid not null references profiles on delete cascade, -- who caused it
  type notification_type not null,
  -- What to open: message -> conversation, swap_offer -> swap offer, comment/like -> post,
  -- rsvp -> event, review -> review, follow -> null (open the actor's profile)
  entity_id uuid,
  read_at timestamptz,
  created_at timestamptz not null default now(),
  check (user_id <> actor_id)
);
create index on notifications (user_id, created_at desc);
create index on notifications (actor_id);

-- Written only through register_device_token().
create table device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade,
  token text not null unique,
  platform device_platform not null,
  created_at timestamptz not null default now()
);
create index on device_tokens (user_id);

-- ---------------------------------------------------------------------------
-- 7. Functions and triggers
-- ---------------------------------------------------------------------------
-- Helpers live in "private", which the API does not expose.
create schema if not exists private;
grant usage on schema private to authenticated;

-- security definer, so the conversation_members policy can use it without recursing.
create function private.my_conversation_ids() returns setof uuid
language sql stable security definer set search_path = '' as $$
  select conversation_id from public.conversation_members where user_id = auth.uid();
$$;

-- One of the two people must be the listing's seller, and either:
--   * the listing is sold and both have sent a message in a conversation about it, or
--   * the seller accepted the other person's swap offer on it.
create function private.can_review(p_reviewee_id uuid, p_listing_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.listings l
    where l.id = p_listing_id
      and l.seller_id in (auth.uid(), p_reviewee_id)
      and (
        (l.status = 'sold' and exists (
          select 1 from public.conversations c
          where c.listing_id = l.id
            and exists (select 1 from public.messages m
                        where m.conversation_id = c.id and m.sender_id = auth.uid())
            and exists (select 1 from public.messages m
                        where m.conversation_id = c.id and m.sender_id = p_reviewee_id)))
        or exists (
          select 1 from public.swap_offers o
          where o.listing_id = l.id
            and o.status = 'accepted'
            and o.offerer_id in (auth.uid(), p_reviewee_id))
      )
  );
$$;

-- Creates the profile at sign-up. It must never fail, or the sign-up fails with it: a
-- missing or taken username becomes "user_xxxxxxxxxxxx", which the user can change later.
-- The app can pass username, full_name and avatar_url as sign-up metadata.
create function private.create_profile() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_generated text := 'user_' || left(replace(new.id::text, '-', ''), 12);
begin
  insert into public.profiles (id, username, full_name, avatar_url)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'username'), ''), v_generated),
    new.raw_user_meta_data ->> 'full_name',
    new.raw_user_meta_data ->> 'avatar_url')
  on conflict (username) do nothing;

  if not found then
    insert into public.profiles (id, username, full_name, avatar_url)
    values (
      new.id,
      v_generated,
      new.raw_user_meta_data ->> 'full_name',
      new.raw_user_meta_data ->> 'avatar_url');
  end if;
  return null;
end;
$$;
create trigger hobiverse_create_profile after insert on auth.users
  for each row execute function private.create_profile();

-- Accounts that signed up before this migration
insert into profiles (id, username)
select id, 'user_' || left(replace(id::text, '-', ''), 12) from auth.users
on conflict do nothing;

-- pending -> cancelled (offerer), pending -> accepted/declined (seller). Nothing else.
-- Accepting reserves both listings, and fails if either one is no longer active.
create function private.handle_swap_offer_status() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_allowed uuid;
  v_reserved int;
begin
  if new.status = old.status then
    return new;
  end if;
  if old.status <> 'pending' then
    raise exception 'This swap offer is already %', old.status;
  end if;

  if new.status = 'cancelled' then
    v_allowed := old.offerer_id;
  else
    select seller_id into v_allowed from public.listings where id = old.listing_id;
  end if;
  -- auth.uid() is null only for admin connections (dashboard, service role).
  if auth.uid() is not null and auth.uid() is distinct from v_allowed then
    raise exception 'Not allowed to set this swap offer to %', new.status
      using errcode = '42501';
  end if;

  if new.status = 'accepted' then
    update public.listings set status = 'reserved'
      where id in (old.listing_id, old.offered_listing_id) and status = 'active';
    get diagnostics v_reserved = row_count;
    if v_reserved <> num_nonnulls(old.listing_id, old.offered_listing_id) then
      raise exception 'A listing in this swap is no longer available';
    end if;
  end if;
  return new;
end;
$$;
create trigger swap_offer_status before update of status on swap_offers
  for each row execute function private.handle_swap_offer_status();

-- Locks the event row so two people cannot both take the last place.
create function private.check_event_capacity() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_capacity int;
begin
  select capacity into v_capacity from public.events where id = new.event_id for update;
  if v_capacity is not null
     and (select count(*) from public.event_rsvps where event_id = new.event_id) >= v_capacity
  then
    raise exception 'This event is full';
  end if;
  return new;
end;
$$;
create trigger event_capacity before insert on event_rsvps
  for each row execute function private.check_event_capacity();

-- A reply must be on the same post as its parent, and its parent must not be a reply.
create function private.check_comment_parent() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.parent_id is not null and not exists (
    select 1 from public.comments
    where id = new.parent_id and post_id = new.post_id and parent_id is null
  ) then
    raise exception 'Replies must be to a top-level comment on the same post';
  end if;
  return new;
end;
$$;
create trigger comment_parent before insert or update of parent_id, post_id on comments
  for each row execute function private.check_comment_parent();

-- Only question posts have a best answer.
create function private.clear_best_answer() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.comments set is_best_answer = false where post_id = new.id and is_best_answer;
  return null;
end;
$$;
create trigger post_no_longer_question after update of type on posts
  for each row when (old.type = 'question' and new.type <> 'question')
  execute function private.clear_best_answer();

-- Post author only, question posts only. Replaces any earlier best answer.
-- Pass is_best = false to remove the mark.
create function mark_best_answer(target_comment_id uuid, is_best boolean default true)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_post public.posts;
begin
  -- Locks the post, so two simultaneous calls cannot conflict.
  select p.* into v_post
  from public.posts p join public.comments c on c.post_id = p.id
  where c.id = target_comment_id
  for update of p;

  if v_post.author_id is null or v_post.author_id is distinct from auth.uid() then
    raise exception 'Only the post author can choose the best answer' using errcode = '42501';
  end if;
  if v_post.type <> 'question' then
    raise exception 'Only question posts have a best answer';
  end if;

  if is_best then
    update public.comments set is_best_answer = false
      where post_id = v_post.id and is_best_answer and id <> target_comment_id;
  end if;
  update public.comments set is_best_answer = coalesce(is_best, false)
    where id = target_comment_id;
end;
$$;

create function private.touch_conversation() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.conversations set last_message_at = now() where id = new.conversation_id;
  return null;
end;
$$;
create trigger message_sent after insert on messages
  for each row execute function private.touch_conversation();

-- ChatRepository.openConversation: returns the existing conversation or creates it.
create function open_conversation(other_user_id uuid, about_listing_id uuid default null)
returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_me uuid := auth.uid();
  v_id uuid;
begin
  if v_me is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  if other_user_id is null or other_user_id = v_me then
    raise exception 'A conversation needs another user';
  end if;
  if about_listing_id is not null and not exists (
    select 1 from public.listings
    where id = about_listing_id and seller_id in (v_me, other_user_id)
  ) then
    raise exception 'Neither user is the seller of this listing';
  end if;

  -- Stops two simultaneous calls from creating the same conversation twice.
  perform pg_advisory_xact_lock(hashtextextended(
    concat_ws(':', least(v_me, other_user_id), greatest(v_me, other_user_id), about_listing_id),
    0));

  select c.id into v_id
  from public.conversations c
  join public.conversation_members a on a.conversation_id = c.id and a.user_id = v_me
  join public.conversation_members b on b.conversation_id = c.id and b.user_id = other_user_id
  where c.listing_id is not distinct from about_listing_id
  order by c.created_at
  limit 1;

  if v_id is null then
    insert into public.conversations (listing_id) values (about_listing_id) returning id into v_id;
    insert into public.conversation_members (conversation_id, user_id)
      values (v_id, v_me), (v_id, other_user_id);
  end if;
  return v_id;
end;
$$;

-- Moves the token to the current user, so a shared phone stops getting the previous
-- user's notifications.
create function register_device_token(device_token text, device device_platform) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'Not signed in' using errcode = '42501';
  end if;
  insert into public.device_tokens (user_id, token, platform)
    values (auth.uid(), device_token, device)
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform;
end;
$$;

-- Notifications. Nobody is notified about their own action. Likes, follows and RSVPs can be
-- toggled, so they notify once: undoing and redoing them does not notify again.
create function private.notify(
  p_user_id uuid, p_actor_id uuid, p_type public.notification_type, p_entity_id uuid
) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_user_id is null or p_user_id = p_actor_id then
    return;
  end if;
  if p_type in ('like', 'follow', 'rsvp') and exists (
    select 1 from public.notifications
    where user_id = p_user_id and actor_id = p_actor_id and type = p_type
      and entity_id is not distinct from p_entity_id
  ) then
    return;
  end if;
  insert into public.notifications (user_id, actor_id, type, entity_id)
    values (p_user_id, p_actor_id, p_type, p_entity_id);
end;
$$;

create function private.notify_on_activity() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_owner uuid;
  v_parent_author uuid;
begin
  case tg_table_name
    when 'messages' then
      perform private.notify(user_id, new.sender_id, 'message', new.conversation_id)
        from public.conversation_members where conversation_id = new.conversation_id;

    when 'swap_offers' then
      select seller_id into v_owner from public.listings where id = new.listing_id;
      if tg_op = 'INSERT' then
        perform private.notify(v_owner, new.offerer_id, 'swap_offer', new.id);
      else -- accepted or declined: tell the offerer
        perform private.notify(new.offerer_id, v_owner, 'swap_offer', new.id);
      end if;

    when 'comments' then
      select author_id into v_owner from public.posts where id = new.post_id;
      perform private.notify(v_owner, new.author_id, 'comment', new.post_id);
      -- A reply also notifies the author of the comment it answers.
      select author_id into v_parent_author from public.comments where id = new.parent_id;
      if v_parent_author is distinct from v_owner then
        perform private.notify(v_parent_author, new.author_id, 'comment', new.post_id);
      end if;

    when 'post_likes' then
      select author_id into v_owner from public.posts where id = new.post_id;
      perform private.notify(v_owner, new.user_id, 'like', new.post_id);

    when 'follows' then
      perform private.notify(new.followee_id, new.follower_id, 'follow', null);

    when 'event_rsvps' then
      select organizer_id into v_owner from public.events where id = new.event_id;
      perform private.notify(v_owner, new.user_id, 'rsvp', new.event_id);

    when 'reviews' then
      perform private.notify(new.reviewee_id, new.reviewer_id, 'review', new.id);
  end case;
  return null;
end;
$$;
create trigger notify after insert on messages
  for each row execute function private.notify_on_activity();
create trigger notify after insert on swap_offers
  for each row execute function private.notify_on_activity();
create trigger notify_answer after update of status on swap_offers
  for each row when (old.status <> new.status and new.status in ('accepted', 'declined'))
  execute function private.notify_on_activity();
create trigger notify after insert on comments
  for each row execute function private.notify_on_activity();
create trigger notify after insert on post_likes
  for each row execute function private.notify_on_activity();
create trigger notify after insert on follows
  for each row execute function private.notify_on_activity();
create trigger notify after insert on event_rsvps
  for each row execute function private.notify_on_activity();
create trigger notify after insert on reviews
  for each row execute function private.notify_on_activity();

revoke execute on all functions in schema private from public;
grant execute on function private.my_conversation_ids(), private.can_review(uuid, uuid)
  to authenticated;
revoke execute on function open_conversation(uuid, uuid), mark_best_answer(uuid, boolean),
  register_device_token(text, device_platform) from public, anon;
grant execute on function open_conversation(uuid, uuid), mark_best_answer(uuid, boolean),
  register_device_token(text, device_platform) to authenticated;

-- ---------------------------------------------------------------------------
-- 8. Grants
-- Explicit, so the result does not depend on the project's "expose new tables" setting.
-- A new table needs its own grants as well as its policies.
-- ---------------------------------------------------------------------------
revoke all on all tables in schema public from anon, authenticated;
grant all on all tables in schema public to service_role;
grant usage, select on all sequences in schema public to service_role;

-- Reference data is readable before sign-in (onboarding, sign-up form).
grant select on governorates, hobbies to anon;
grant select on all tables in schema public to authenticated;

grant insert, update, delete on
  user_hobbies, listings, listing_images, posts, post_images, events to authenticated;
grant update on profiles to authenticated; -- rows are created by private.create_profile()
grant insert, delete on
  swap_offers, saved_listings, reviews, post_likes, follows, event_rsvps, messages
  to authenticated;
grant insert (id, post_id, author_id, parent_id, body) on comments to authenticated;
grant insert on reports to authenticated;
grant delete on comments, notifications, device_tokens to authenticated;

-- Only these columns can be changed after the row is created.
grant update (status) on swap_offers to authenticated;
grant update (rating, comment) on reviews to authenticated;
grant update (body) on comments to authenticated;
grant update (last_read_at) on conversation_members to authenticated;
grant update (read_at) on notifications to authenticated;

-- ---------------------------------------------------------------------------
-- 9. Row level security
-- "(select auth.uid())" is evaluated once per query instead of once per row.
-- A policy without "with check" reuses its "using" condition for the new row.
-- ---------------------------------------------------------------------------
alter table governorates enable row level security;
alter table hobbies enable row level security;
alter table user_hobbies enable row level security;
alter table listings enable row level security;
alter table listing_images enable row level security;
alter table swap_offers enable row level security;
alter table saved_listings enable row level security;
alter table reviews enable row level security;
alter table posts enable row level security;
alter table post_images enable row level security;
alter table comments enable row level security;
alter table post_likes enable row level security;
alter table follows enable row level security;
alter table events enable row level security;
alter table event_rsvps enable row level security;
alter table reports enable row level security;
alter table hobby_guides enable row level security;
alter table conversations enable row level security;
alter table conversation_members enable row level security;
alter table messages enable row level security;
alter table notifications enable row level security;
alter table device_tokens enable row level security;

-- Reference data and guides: read-only in the app, edited through migrations or the dashboard.
create policy "anyone can read" on governorates for select to anon, authenticated using (true);
create policy "anyone can read" on hobbies for select to anon, authenticated using (true);
create policy "signed-in users can read" on hobby_guides for select to authenticated using (true);

-- Public content: any signed-in user can read it.
create policy "signed-in users can read" on user_hobbies for select to authenticated using (true);
create policy "signed-in users can read" on listings for select to authenticated using (true);
create policy "signed-in users can read" on listing_images for select to authenticated using (true);
create policy "signed-in users can read" on reviews for select to authenticated using (true);
create policy "signed-in users can read" on posts for select to authenticated using (true);
create policy "signed-in users can read" on post_images for select to authenticated using (true);
create policy "signed-in users can read" on comments for select to authenticated using (true);
create policy "signed-in users can read" on post_likes for select to authenticated using (true);
create policy "signed-in users can read" on follows for select to authenticated using (true);
create policy "signed-in users can read" on events for select to authenticated using (true);
create policy "signed-in users can read" on event_rsvps for select to authenticated using (true);

-- Profiles: the read and update policies are in the init migration.
create policy "owner writes" on user_hobbies
  for all to authenticated using (user_id = (select auth.uid()));

-- Marketplace
create policy "owner writes" on listings
  for all to authenticated using (seller_id = (select auth.uid()));
create policy "listing owner writes" on listing_images
  for all to authenticated using (exists (
    select 1 from listings l
    where l.id = listing_images.listing_id and l.seller_id = (select auth.uid())));
create policy "owner only" on saved_listings
  for all to authenticated using (user_id = (select auth.uid()));

create policy "offerer and seller can read" on swap_offers
  for select to authenticated using (
    offerer_id = (select auth.uid())
    or exists (select 1 from listings l
               where l.id = swap_offers.listing_id and l.seller_id = (select auth.uid())));
create policy "offer on someone else's active swap listing" on swap_offers
  for insert to authenticated with check (
    offerer_id = (select auth.uid())
    and status = 'pending'
    and exists (select 1 from listings l
                where l.id = swap_offers.listing_id and l.type = 'swap'
                  and l.status = 'active' and l.seller_id <> (select auth.uid()))
    and (offered_listing_id is null
         or exists (select 1 from listings l
                    where l.id = swap_offers.offered_listing_id
                      and l.status = 'active' and l.seller_id = (select auth.uid()))));
-- Who may set which status is enforced by private.handle_swap_offer_status().
create policy "offerer and seller change the status" on swap_offers
  for update to authenticated using (
    offerer_id = (select auth.uid())
    or exists (select 1 from listings l
               where l.id = swap_offers.listing_id and l.seller_id = (select auth.uid())));
create policy "offerer deletes a pending offer" on swap_offers
  for delete to authenticated using (offerer_id = (select auth.uid()) and status = 'pending');

create policy "review after a deal" on reviews
  for insert to authenticated with check (
    reviewer_id = (select auth.uid()) and private.can_review(reviewee_id, listing_id));
create policy "reviewer updates" on reviews
  for update to authenticated using (reviewer_id = (select auth.uid()));
create policy "reviewer deletes" on reviews
  for delete to authenticated using (reviewer_id = (select auth.uid()));

-- Community
create policy "owner writes" on posts
  for all to authenticated using (author_id = (select auth.uid()));
create policy "post owner writes" on post_images
  for all to authenticated using (exists (
    select 1 from posts p
    where p.id = post_images.post_id and p.author_id = (select auth.uid())));
create policy "owner writes" on comments
  for all to authenticated using (author_id = (select auth.uid()));
create policy "owner writes" on post_likes
  for all to authenticated using (user_id = (select auth.uid()));
create policy "follower writes" on follows
  for all to authenticated using (follower_id = (select auth.uid()));

-- Events
create policy "organizer writes" on events
  for all to authenticated using (organizer_id = (select auth.uid()));
create policy "owner writes" on event_rsvps
  for all to authenticated using (user_id = (select auth.uid()));

-- Reports: moderators work through the dashboard.
create policy "reporter can read" on reports
  for select to authenticated using (reporter_id = (select auth.uid()));
create policy "users file reports" on reports
  for insert to authenticated with check (
    reporter_id = (select auth.uid()) and status = 'open');

-- Chat
create policy "members can read" on conversations
  for select to authenticated using (id in (select private.my_conversation_ids()));
create policy "members can read" on conversation_members
  for select to authenticated using (conversation_id in (select private.my_conversation_ids()));
create policy "members update their own row" on conversation_members
  for update to authenticated using (user_id = (select auth.uid()));
create policy "members can read" on messages
  for select to authenticated using (conversation_id in (select private.my_conversation_ids()));
create policy "members send as themselves" on messages
  for insert to authenticated with check (
    sender_id = (select auth.uid())
    and conversation_id in (select private.my_conversation_ids()));
create policy "sender deletes" on messages
  for delete to authenticated using (sender_id = (select auth.uid()));

-- Notifications: no insert policy, because only the triggers create them.
create policy "receiver can read" on notifications
  for select to authenticated using (user_id = (select auth.uid()));
create policy "receiver marks as read" on notifications
  for update to authenticated using (user_id = (select auth.uid()));
create policy "receiver deletes" on notifications
  for delete to authenticated using (user_id = (select auth.uid()));

create policy "owner can read" on device_tokens
  for select to authenticated using (user_id = (select auth.uid()));
create policy "owner deletes" on device_tokens
  for delete to authenticated using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- 10. Storage
-- Paths: {user_id}/...                     avatars, listing-images, post-images (public URLs)
--        {user_id}/{conversation_id}/...   chat-images (private, signed URLs)
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
select b, b, b <> 'chat-images', 5242880, array['image/jpeg', 'image/png', 'image/webp']
from unnest(array['avatars', 'listing-images', 'post-images', 'chat-images']) as b;

create policy "hobiverse: users read their own files" on storage.objects
  for select to authenticated using (
    bucket_id in ('avatars', 'listing-images', 'post-images', 'chat-images')
    and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "hobiverse: members read chat images" on storage.objects
  for select to authenticated using (
    bucket_id = 'chat-images'
    and (storage.foldername(name))[2] in (select c::text from private.my_conversation_ids() c));

create policy "hobiverse: users upload to their own folder" on storage.objects
  for insert to authenticated with check (
    bucket_id in ('avatars', 'listing-images', 'post-images', 'chat-images')
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (bucket_id <> 'chat-images'
         or (storage.foldername(name))[2] in (select c::text from private.my_conversation_ids() c)));

create policy "hobiverse: users replace their own files" on storage.objects
  for update to authenticated using (
    bucket_id in ('avatars', 'listing-images', 'post-images')
    and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "hobiverse: users delete their own files" on storage.objects
  for delete to authenticated using (
    bucket_id in ('avatars', 'listing-images', 'post-images', 'chat-images')
    and (storage.foldername(name))[1] = (select auth.uid())::text);

-- ---------------------------------------------------------------------------
-- 11. Realtime (RLS still applies to what each user receives)
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table messages, notifications;
