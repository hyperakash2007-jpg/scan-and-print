-- Scan And Print: secure shop creation RPC
-- Run this once in Supabase SQL Editor.
create or replace function public.create_shop_for_current_user(
  p_shop_name text,
  p_phone text default null,
  p_address text default null
)
returns uuid
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_user_id uuid := auth.uid();
  v_shop_id uuid;
begin
  if v_user_id is null then
    raise exception 'You must be logged in to create a shop';
  end if;
  if nullif(trim(p_shop_name), '') is null then
    raise exception 'Shop name is required';
  end if;

  insert into public.shops(owner_id, shop_name, phone, address)
  values (v_user_id, trim(p_shop_name), nullif(trim(p_phone), ''), nullif(trim(p_address), ''))
  returning id into v_shop_id;

  insert into public.shop_members(shop_id, user_id, role)
  values (v_shop_id, v_user_id, 'owner');

  return v_shop_id;
end;
$$;

revoke all on function public.create_shop_for_current_user(text, text, text) from public;
grant execute on function public.create_shop_for_current_user(text, text, text) to authenticated;
