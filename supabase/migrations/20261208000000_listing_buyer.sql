-- M1: records who got a listing, so both people can review each other.

-- Who got the item. Null means "someone outside Hobiverse" or not completed.
-- Like the rest of a listing, signed-in users can read it.
alter table listings
  add column buyer_id uuid references profiles on delete set null,
  add constraint buyer_is_not_seller check (buyer_id <> seller_id);
create index on listings (buyer_id);

-- A seller can only record someone they really dealt with, and only once. Otherwise they
-- could name any user as the buyer and review them.
create function private.check_listing_buyer() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if new.buyer_id is not null then
      raise exception 'A new listing cannot have a buyer';
    end if;
    return new;
  end if;
  if new.buyer_id is not distinct from old.buyer_id then
    return new;
  end if;
  -- A deleted profile clears the column (on delete set null).
  if old.buyer_id is not null then
    if new.buyer_id is null
       and not exists (select 1 from public.profiles where id = old.buyer_id) then
      return new;
    end if;
    raise exception 'The buyer cannot be changed';
  end if;

  if new.status <> 'sold' then
    raise exception 'Only a completed listing can have a buyer';
  end if;
  if not exists (
       select 1 from public.conversations c
       join public.conversation_members m on m.conversation_id = c.id
       where c.listing_id = new.id and m.user_id = new.buyer_id)
     and not exists (
       select 1 from public.swap_offers o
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
revoke execute on function private.check_listing_buyer() from public;
create trigger listing_buyer before insert or update of buyer_id on listings
  for each row execute function private.check_listing_buyer();

-- The people the signed-in seller can pick in "Who got it?".
create function listing_buyer_candidates(about_listing_id uuid)
returns table (id uuid, username text, full_name text, avatar_url text)
language sql stable security definer set search_path = '' as $$
  select distinct p.id, p.username, p.full_name, p.avatar_url
  from public.listings l
  join public.conversations c on c.listing_id = l.id
  join public.conversation_members m on m.conversation_id = c.id and m.user_id <> l.seller_id
  join public.profiles p on p.id = m.user_id
  where l.id = about_listing_id and l.seller_id = auth.uid();
$$;

-- Completes both listings of an accepted swap. Either of the two people can call it, which
-- RLS alone cannot allow: each person owns only one of the listings.
create function complete_swap(offer_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_listing uuid;
  v_offered uuid;
  v_offerer uuid;
  v_seller uuid;
begin
  select o.listing_id, o.offered_listing_id, o.offerer_id, l.seller_id
    into v_listing, v_offered, v_offerer, v_seller
  from public.swap_offers o
  join public.listings l on l.id = o.listing_id
  where o.id = offer_id and o.status = 'accepted';

  if v_listing is null or auth.uid() is null or auth.uid() not in (v_seller, v_offerer) then
    raise exception 'Not allowed to complete this swap' using errcode = '42501';
  end if;

  update public.listings set status = 'sold', buyer_id = v_offerer
    where id = v_listing and status <> 'sold';
  update public.listings set status = 'sold', buyer_id = v_seller
    where id = v_offered and status <> 'sold';
end;
$$;

revoke execute on function listing_buyer_candidates(uuid), complete_swap(uuid) from public, anon;
grant execute on function listing_buyer_candidates(uuid), complete_swap(uuid) to authenticated;

-- A sold listing is now reviewed by its seller and its recorded buyer only. They must still
-- both have sent a message about it. Accepted swap offers work as before.
create or replace function private.can_review(p_reviewee_id uuid, p_listing_id uuid)
returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.listings l
    where l.id = p_listing_id
      and l.seller_id in (auth.uid(), p_reviewee_id)
      and (
        (l.status = 'sold' and l.buyer_id in (auth.uid(), p_reviewee_id) and exists (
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
