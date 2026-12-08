-- Run once in Supabase > SQL Editor (after update.sql)
alter table customers
  add column if not exists trn text, add column if not exists vat_path text,
  add column if not exists extra_paths text[] default '{}',
  add column if not exists status text default 'new', add column if not exists admin_note text,
  add column if not exists status_at timestamptz;
update customers set status='new' where status is null;
update customers set status='submitted' where submitted_at is not null and status='new';

drop function if exists get_invite(text);
drop function if exists submit_form(text,text,text,text,date,text,date,text,text,text,text);

create function get_invite(t text) returns table(tl_none boolean,status text,admin_note text,customer_id text,legal_name text,owner_name text,tl_no text,tl_expiry date,eid_no text,eid_expiry date,trn text,mobile text,email text,has_tl boolean,has_eid boolean,has_vat boolean)
language sql security definer set search_path=public as $$
 select coalesce(c.tl_none,false),c.status,c.admin_note,c.customer_id,c.legal_name,c.owner_name,c.tl_no,c.tl_expiry,c.eid_no,c.eid_expiry,c.trn,c.mobile,c.email,
  c.tl_path is not null,c.eid_path is not null,c.vat_path is not null from customers c where c.token=t $$;

create function submit_form(t text,p_name text,p_owner text,p_tl_no text,p_tl_expiry date,p_eid_no text,p_eid_expiry date,p_trn text,p_mobile text,p_email text,p_tl_path text,p_eid_path text,p_vat_path text,p_extra text[])
returns boolean language plpgsql security definer set search_path=public as $$
begin
 update customers set legal_name=p_name,owner_name=p_owner,tl_no=p_tl_no,tl_expiry=p_tl_expiry,eid_no=p_eid_no,eid_expiry=p_eid_expiry,trn=p_trn,mobile=p_mobile,email=p_email,
  tl_path=coalesce(p_tl_path,tl_path),eid_path=coalesce(p_eid_path,eid_path),
  vat_path=case when p_trn is null then null else coalesce(p_vat_path,vat_path) end,
  extra_paths=coalesce(extra_paths,'{}')||coalesce(p_extra,'{}'),
  agreed=true,agreed_at=now(),submitted_at=now(),status='submitted',admin_note=null,status_at=now()
 where token=t and (submitted_at is null or status='info_needed');
 return found;
end $$;
grant execute on function get_invite(text) to anon,authenticated;
grant execute on function submit_form(text,text,text,text,date,text,date,text,text,text,text,text,text,text[]) to anon,authenticated;
notify pgrst,'reload schema';
