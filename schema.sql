-- Run once in a new Supabase project. Disable public signup and manually create exactly four Auth users.
-- Insert their IDs and display names after provisioning; do not publish real IDs/emails in GitHub.
begin;
create table public.members (
 slot integer primary key check(slot between 1 and 4),
 user_id uuid not null unique references auth.users(id) on delete restrict,
 name text not null check(length(name) between 1 and 32)
);
create table public.household (
 id int primary key check(id=1),
 version int not null default 0,
 data jsonb not null default '{}'::jsonb
);
insert into public.household(id) values(1);
create table public.budgets (
 period_start date not null, slot int not null references public.members(slot),
 amount_cents integer not null check(amount_cents between 0 and 1000000),
 updated_at timestamptz not null default now(),
 primary key(period_start,slot)
);
create table public.receipts (
 week_start date primary key,
 period_start date not null,
 total_cents integer not null check(total_cents between 0 and 1000000),
 store_name text not null, store_address text not null,
 basket jsonb not null default '{}'::jsonb,
 recorded_by integer not null references public.members(slot),
 recorded_at timestamptz not null default now(),
 check(week_start=period_start or week_start=period_start+7)
);
create function public.my_slot() returns int language sql stable security definer set search_path='' as $$
 select slot from public.members where user_id=auth.uid();
$$;
revoke all on function public.my_slot() from public;
grant execute on function public.my_slot() to authenticated;
alter table public.members enable row level security;
alter table public.household enable row level security;
alter table public.budgets enable row level security;
alter table public.receipts enable row level security;
create policy member_read on public.members for select to authenticated using(public.my_slot() is not null);
create policy household_read on public.household for select to authenticated using(public.my_slot() is not null);
create policy budget_read on public.budgets for select to authenticated using(public.my_slot() is not null);
create policy receipt_read on public.receipts for select to authenticated using(public.my_slot() is not null);
revoke all on public.members, public.household, public.budgets, public.receipts from anon, authenticated;
grant select on public.members, public.household, public.budgets, public.receipts to authenticated;
-- No direct client write grants; all mutations pass through these functions.
create function public.save_household(expected_version int,new_data jsonb) returns int
language plpgsql security definer set search_path='' as $$
declare v int; old_anchor text; new_anchor text;
begin
 if public.my_slot() is null then raise exception 'Not an approved member'; end if;
 if jsonb_typeof(new_data) <> 'object' or octet_length(new_data::text)>500000 then raise exception 'Invalid household data'; end if;
 select coalesce(data->>'anchor','2026-12-28') into old_anchor from public.household where id=1 for update;
 new_anchor:=coalesce(new_data->>'anchor','2026-12-28');
 if old_anchor<>new_anchor and (exists(select 1 from public.budgets) or exists(select 1 from public.receipts)) then raise exception 'Cannot change cycle anchor after submissions'; end if;
 perform new_anchor::date;
 update public.household set data=new_data - 'members' - 'cycles' - 'receipts' - 'version', version=version+1
 where id=1 and version=expected_version returning version into v;
 if v is null then raise exception 'Household changed on another device; refresh and retry'; end if;
 return v;
end;$$;
create function public.submit_budget(p_period date,p_amount int) returns void
language plpgsql security definer set search_path='' as $$
declare s int; used int; anchor_date date;
begin
 s:=public.my_slot();
 if s is null then raise exception 'Not an approved member'; end if;
 if p_amount is null or p_amount<0 or p_amount>1000000 then raise exception 'Invalid amount'; end if;
 select coalesce(data->>'anchor','2026-12-28')::date into anchor_date from public.household where id=1 for update;
 if p_period is null or mod(p_period-anchor_date,14)<>0 then raise exception 'Invalid cycle date'; end if;
 select coalesce(sum(total_cents/4+case when s<=mod(total_cents,4) then 1 else 0 end),0) into used
 from public.receipts where period_start=p_period;
 if p_amount<used then raise exception 'Amount is below your recorded spending'; end if;
 insert into public.budgets(period_start,slot,amount_cents) values(p_period,s,p_amount)
 on conflict(period_start,slot) do update set amount_cents=excluded.amount_cents,updated_at=now();
end;$$;
create function public.record_receipt(p_period date,p_week date,p_total int,p_store text,p_address text,p_inventory jsonb,p_basket jsonb,expected_version int) returns void
language plpgsql security definer set search_path='' as $$
declare s int; b record; used int; v int; n int; anchor_date date;
begin
 s:=public.my_slot();
 if s is null then raise exception 'Not an approved member'; end if;
 if p_week is null or p_period is null or p_week not in (p_period,p_period+7) or p_total is null or p_total < 0 or p_total>1000000 or length(trim(p_store)) not between 1 and 100 or length(trim(p_address)) not between 1 and 200 or jsonb_typeof(p_inventory)<>'object' then raise exception 'Invalid receipt'; end if;
 select version,coalesce(data->>'anchor','2026-12-28')::date into v,anchor_date from public.household where id=1 for update;
 if mod(p_period-anchor_date,14)<>0 or jsonb_typeof(p_basket)<>'object' or octet_length(p_basket::text)>50000 then raise exception 'Invalid cycle or basket'; end if;
 if v<>expected_version then raise exception 'Household changed; refresh and retry'; end if;
 select count(*) into n from public.budgets where period_start=p_period;
 if n<>4 then raise exception 'All 4 budgets must be submitted'; end if;
 for b in select * from public.budgets where period_start=p_period loop
  select coalesce(sum(total_cents/4+case when b.slot<=mod(total_cents,4) then 1 else 0 end),0) into used
  from public.receipts where period_start=p_period;
  if used+p_total/4+case when b.slot<=mod(p_total,4) then 1 else 0 end>b.amount_cents then raise exception 'Receipt exceeds a member budget'; end if;
 end loop;
 insert into public.receipts(week_start,period_start,total_cents,store_name,store_address,basket,recorded_by)
 values(p_week,p_period,p_total,p_store,p_address,p_basket,s);
 update public.household set data=jsonb_set(data,'{pantry}',p_inventory,true),version=version+1 where id=1;
end;$$;
revoke all on function public.save_household(int,jsonb), public.submit_budget(date,int), public.record_receipt(date,date,int,text,text,jsonb,jsonb,int) from public;
grant execute on function public.save_household(int,jsonb), public.submit_budget(date,int), public.record_receipt(date,date,int,text,text,jsonb,jsonb,int) to authenticated;
commit;
-- After creating the four Auth users, insert through the SQL editor:
-- insert into public.members(slot,user_id,name) values
-- (1,'AUTH-UUID-1','Member 1'),(2,'AUTH-UUID-2','Member 2'),
-- (3,'AUTH-UUID-3','Member 3'),(4,'AUTH-UUID-4','Member 4');
