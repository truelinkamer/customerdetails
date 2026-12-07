-- Run once in Supabase > SQL Editor (after the first supabase.sql)
alter table customers alter column legal_name drop not null;
alter table customers add column if not exists owner_name text, add column if not exists eid_no text, add column if not exists tl_none boolean default false;

drop function if exists get_invite(text);
drop function if exists submit_form(text,text,date,date,text,text,text,text);

create function get_invite(t text) returns table(tl_none boolean, submitted boolean)
language sql security definer set search_path=public as $$
 select coalesce(tl_none,false), submitted_at is not null from customers where token=t $$;

create function submit_form(t text,p_name text,p_owner text,p_tl_no text,p_tl_expiry date,p_eid_no text,p_eid_expiry date,p_mobile text,p_email text,p_tl_path text,p_eid_path text)
returns boolean language plpgsql security definer set search_path=public as $$
begin
 update customers set legal_name=p_name,owner_name=p_owner,tl_no=p_tl_no,tl_expiry=p_tl_expiry,eid_no=p_eid_no,eid_expiry=p_eid_expiry,
  mobile=p_mobile,email=p_email,tl_path=p_tl_path,eid_path=p_eid_path,agreed=true,agreed_at=now(),submitted_at=now()
 where token=t and submitted_at is null;
 return found;
end $$;
grant execute on function get_invite(text) to anon;
grant execute on function submit_form(text,text,text,text,date,text,date,text,text,text,text) to anon;

drop policy if exists up on storage.objects;
create policy up on storage.objects for insert to anon,authenticated with check(bucket_id='docs');
