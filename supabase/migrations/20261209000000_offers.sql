-- M1: swap offers become "offers" of three types (buy, swap, free), so asking to buy or to
-- have an item happens in the app. Existing swap offers are kept as type 'swap'.

-- ---------------------------------------------------------------------------
-- 1. Table
-- Grants, policies, indexes and triggers follow a renamed table.
-- ---------------------------------------------------------------------------
alter type swap_offer_status rename to offer_status;
create type offer_type as enum ('buy', 'swap', 'free');

alter table swap_offers rename to offers;
alter index swap_offers_one_pending rename to offers_one_pending;

-- The default only labels the rows that already exist.
alter table offers add column type offer_type not null default 'swap';
alter table offers alter column type drop default;

-- Only a swap offers something in return. Buy and free requests may have just a message,
-- or nothing at all.
alter table offers
  drop constraint swap_offers_check,
  drop constraint swap_offers_check1,
  add constraint offer_matches_type check (
    case type
      when 'swap' then offered_listing_id is not null or message is not null
      else offered_listing_id is null
    end
  ),
  add constraint offered_is_another_listing check (offered_listing_id <> listing_id);

-- buy -> a sale, swap -> a swap, free -> a giveaway.
drop policy "offer on someone else's active swap listing" on offers;
create policy "offer on someone else's active listing" on offers
  for insert to authenticated with check (
    offerer_id = (select auth.uid())
    and status = 'pending'
    and exists (select 1 from listings l
                where l.id = offers.listing_id and l.status = 'active'
                  and l.seller_id <> (select auth.uid())
                  and l.type = case offers.type
                        when 'buy' then 'sell'::listing_type
                        when 'swap' then 'swap'::listing_type
                        else 'giveaway'::listing_type
                      end)
    and (offered_listing_id is null
         or exists (select 1 from listings l
                    where l.id = offers.offered_listing_id
                      and l.status = 'active' and l.seller_id = (select auth.uid()))));

-- ---------------------------------------------------------------------------
-- 2. Who can change the status, and what accepting does
-- ---------------------------------------------------------------------------
drop trigger swap_offer_status on offers;
drop function private.handle_swap_offer_status();

-- pending -> cancelled (offerer), pending -> accepted/declined (seller). Nothing else.
create function private.check_offer_status() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_allowed uuid;
begin
  if new.status = old.status then
    return new;
  end if;
  if old.status <> 'pending' then
    raise exception 'This offer is already %', old.status;
  end if;
  -- A depth above 1 is the automatic decline below, not something the user asked for.
  if pg_trigger_depth() > 1 then
    return new;
  end if;

  if new.status = 'cancelled' then
    v_allowed := old.offerer_id;
  else
    select seller_id into v_allowed from public.listings where id = old.listing_id;
  end if;
  -- auth.uid() is null only for admin connections (dashboard, service role).
  if auth.uid() is not null and auth.uid() is distinct from v_allowed then
    raise exception 'Not allowed to set this offer to %', new.status
      using errcode = '42501';
  end if;
  return new;
end;
$$;

-- Accepting reserves the listing (both listings for a swap), records who is getting each
-- one, and declines the other pending offers on them. It all fails together if either
-- listing is no longer active.
create function private.accept_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_seller uuid;
  v_reserved int;
  v_total int;
begin
  select seller_id into v_seller from public.listings where id = new.listing_id;

  update public.listings set status = 'reserved', buyer_id = new.offerer_id
    where id = new.listing_id and status = 'active';
  get diagnostics v_total = row_count;
  update public.listings set status = 'reserved', buyer_id = v_seller
    where id = new.offered_listing_id and status = 'active';
  get diagnostics v_reserved = row_count;
  if v_total + v_reserved <> num_nonnulls(new.listing_id, new.offered_listing_id) then
    raise exception 'A listing in this offer is no longer available';
  end if;

  update public.offers set status = 'declined'
    where status = 'pending' and id <> new.id
      and listing_id in (new.listing_id, new.offered_listing_id);
  return null;
end;
$$;

revoke execute on function private.check_offer_status(), private.accept_offer() from public;
create trigger offer_status before update of status on offers
  for each row execute function private.check_offer_status();
create trigger offer_accepted after update of status on offers
  for each row when (old.status = 'pending' and new.status = 'accepted')
  execute function private.accept_offer();

-- ---------------------------------------------------------------------------
-- 3. The buyer is now recorded when an offer is accepted, before the item is handed over
-- ---------------------------------------------------------------------------
create or replace function private.check_listing_buyer() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if new.buyer_id is not null then
      raise exception 'A new listing cannot have a buyer';
    end if;
    return new;
  end if;

  -- A deleted profile clears the column (on delete set null).
  if old.buyer_id is not null and new.buyer_id is null
     and not exists (select 1 from public.profiles where id = old.buyer_id) then
    return new;
  end if;
  -- A completed deal is final. Otherwise a seller could reopen it, name someone else
  -- and review them too.
  if old.status = 'sold' and old.buyer_id is not null
     and (new.status <> 'sold' or new.buyer_id is distinct from old.buyer_id) then
    raise exception 'A completed deal cannot be changed';
  end if;
  if new.buyer_id is not distinct from old.buyer_id or new.buyer_id is null then
    return new;
  end if;

  if new.status = 'active' then
    raise exception 'Only a reserved or completed listing can have a buyer';
  end if;
  if not exists (
       select 1 from public.conversations c
       join public.conversation_members m on m.conversation_id = c.id
       where c.listing_id = new.id and m.user_id = new.buyer_id)
     and not exists (
       select 1 from public.offers o
       join public.listings wanted on wanted.id = o.listing_id
       where o.status = 'accepted'
         and ((o.listing_id = new.id and o.offerer_id = new.buyer_id)
              or (o.offered_listing_id = new.id and wanted.seller_id = new.buyer_id)))
  then
    raise exception 'This person has not contacted you about the listing';
  end if;
  return new;
end;
$$;
drop trigger listing_buyer on listings;
create trigger listing_buyer before insert or update of buyer_id, status on listings
  for each row execute function private.check_listing_buyer();

-- Swaps accepted before this migration have no recorded buyer yet.
update listings l set buyer_id = o.offerer_id
  from offers o
  where o.status = 'accepted' and o.listing_id = l.id
    and l.buyer_id is null and l.status in ('reserved', 'sold');
update listings l set buyer_id = wanted.seller_id
  from offers o
  join listings wanted on wanted.id = o.listing_id
  where o.status = 'accepted' and o.offered_listing_id = l.id
    and l.buyer_id is null and l.status in ('reserved', 'sold');

-- ---------------------------------------------------------------------------
-- 4. Completing a deal that came from an accepted offer
-- ---------------------------------------------------------------------------
drop function complete_swap(uuid);

-- The seller can complete any offer. For a swap the other person can too, which RLS alone
-- cannot allow: each person owns only one of the listings.
create function complete_offer(offer_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_listing uuid;
  v_offered uuid;
  v_offerer uuid;
  v_seller uuid;
  v_type public.offer_type;
begin
  select o.listing_id, o.offered_listing_id, o.offerer_id, l.seller_id, o.type
    into v_listing, v_offered, v_offerer, v_seller, v_type
  from public.offers o
  join public.listings l on l.id = o.listing_id
  where o.id = offer_id and o.status = 'accepted';

  if v_listing is null or auth.uid() is null
     or not (auth.uid() = v_seller or (v_type = 'swap' and auth.uid() = v_offerer)) then
    raise exception 'Not allowed to complete this deal' using errcode = '42501';
  end if;

  update public.listings set status = 'sold', buyer_id = v_offerer
    where id = v_listing and status <> 'sold';
  update public.listings set status = 'sold', buyer_id = v_seller
    where id = v_offered and status <> 'sold';
end;
$$;
revoke execute on function complete_offer(uuid) from public, anon;
grant execute on function complete_offer(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- 5. Reviews: only after the deal is completed, between the seller and the buyer. They
-- agreed on it through an accepted offer, or both sent a message about the item.
-- ---------------------------------------------------------------------------
create or replace function private.can_review(p_reviewee_id uuid, p_listing_id uuid)
returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.listings l
    where l.id = p_listing_id
      and l.status = 'sold'
      and l.seller_id in (auth.uid(), p_reviewee_id)
      and l.buyer_id in (auth.uid(), p_reviewee_id)
      and (
        exists (
          select 1 from public.offers o
          where o.listing_id = l.id
            and o.status = 'accepted'
            and o.offerer_id = l.buyer_id)
        or exists (
          select 1 from public.conversations c
          where c.listing_id = l.id
            and exists (select 1 from public.messages m
                        where m.conversation_id = c.id and m.sender_id = auth.uid())
            and exists (select 1 from public.messages m
                        where m.conversation_id = c.id and m.sender_id = p_reviewee_id))
      )
  );
$$;

-- ---------------------------------------------------------------------------
-- 6. Notifications: M4's function, unchanged except for the table's new name.
-- The notification type stays 'swap_offer' for all three types; entity_id is the offer.
-- ---------------------------------------------------------------------------
create or replace function private.notify_on_activity() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_owner uuid;
  v_parent_author uuid;
begin
  case tg_table_name
    when 'messages' then
      perform private.notify(user_id, new.sender_id, 'message', new.conversation_id)
        from public.conversation_members where conversation_id = new.conversation_id;

    when 'offers' then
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
