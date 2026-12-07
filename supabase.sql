create table customers(
 id uuid primary key default gen_random_uuid(),
 token text unique not null default encode(gen_random_bytes(12),'hex'),
 customer_id text, legal_name text not null, amount numeric, due_date date,
 tl_no text, tl_expiry date, eid_expiry date, mobile text, email text,
 tl_path text, eid_path text, agreed boolean default false, agreed_at timestamptz,
 submitted_at timestamptz, created_at timestamptz default now());
alter table customers enable row level security;
create policy admin_all on customers for all to authenticated using(true) with check(true);

create function get_invite(t text) returns table(legal_name text,customer_id text,amount numeric,due_date date,submitted boolean)
language sql security definer as $$ select legal_name,customer_id,amount,due_date,submitted_at is not null from customers where token=t $$;

create function submit_form(t text,p_tl_no text,p_tl_expiry date,p_eid_expiry date,p_mobile text,p_email text,p_tl_path text,p_eid_path text)
returns boolean language plpgsql security definer as $$
begin
 update customers set tl_no=p_tl_no,tl_expiry=p_tl_expiry,eid_expiry=p_eid_expiry,mobile=p_mobile,email=p_email,
 tl_path=p_tl_path,eid_path=p_eid_path,agreed=true,agreed_at=now(),submitted_at=now()
 where token=t and submitted_at is null;
 return found;
end $$;
grant execute on function get_invite,submit_form to anon;

insert into storage.buckets(id,name,public) values('docs','docs',false);
create policy up on storage.objects for insert to anon with check(bucket_id='docs');
create policy rd on storage.objects for select to authenticated using(bucket_id='docs');
