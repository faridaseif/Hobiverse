-- Initial schema. Merged by Member 1 (schema lead); each member drafts their own tables.
-- Enum values MUST match lib/core/constants/enums.dart.

create type listing_type as enum ('sell', 'swap', 'giveaway');
create type listing_condition as enum ('brand_new', 'like_new', 'good', 'fair');
create type listing_status as enum ('active', 'reserved', 'sold');
create type post_type as enum ('discussion', 'question', 'showcase');
create type event_type as enum ('workshop', 'meetup');

-- Shared reference tables
create table governorates (
  id serial primary key,
  name_en text not null,
  name_ar text not null
);

create table hobbies (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name_en text not null,
  name_ar text not null,
  icon text
);

-- M4: profiles
create table profiles (
  id uuid primary key references auth.users on delete cascade,
  username text unique not null,
  full_name text,
  avatar_url text,
  bio text,
  governorate_id int references governorates,
  lat double precision,
  lng double precision,
  created_at timestamptz not null default now()
);

create table user_hobbies (
  user_id uuid references profiles on delete cascade,
  hobby_id uuid references hobbies on delete cascade,
  level text,
  primary key (user_id, hobby_id)
);

-- TODO(M1): listings, listing_images, swap_offers, saved_listings, reviews
-- TODO(M2): posts, post_images, comments, post_likes, follows, events, event_rsvps, reports
-- TODO(M3): hobby_guides
-- TODO(M4): conversations, conversation_members, messages, notifications, device_tokens

alter table profiles enable row level security;
create policy "profiles are readable by signed-in users" on profiles
  for select to authenticated using (true);
create policy "users edit their own profile" on profiles
  for update to authenticated using (auth.uid() = id);
