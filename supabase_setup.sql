-- Production setup for Teacher Evaluation PWA
create extension if not exists pgcrypto with schema extensions;

create table if not exists app_users(
  u text primary key,
  n text not null,
  r text not null default 't' check (r in ('a','t')),
  p text not null,
  cl jsonb not null default '[]',
  period text not null default 'الصباحية' check (period in ('الصباحية','المسائية'))
);
alter table app_users add column if not exists period text not null default 'الصباحية';

create table if not exists evidence(
  key text primary key,
  uid text not null,
  img text not null,
  updated_at timestamptz not null default now()
);
create table if not exists weeks(
  key text primary key,
  note text default '',
  ok boolean default false,
  updated_at timestamptz not null default now()
);
create table if not exists app_sessions(
  token uuid primary key default gen_random_uuid(),
  u text not null references app_users(u) on delete cascade,
  expires_at timestamptz not null default now() + interval '12 hours'
);

alter table app_users enable row level security;
alter table evidence enable row level security;
alter table weeks enable row level security;
alter table app_sessions enable row level security;

-- No direct table access through the public anon key. All access goes through
-- security-definer RPC functions below.
drop policy if exists ev_all on evidence;
drop policy if exists wk_all on weeks;

create or replace function app_login(pu text,pp text) returns json
language plpgsql security definer set search_path=public,extensions as $$
declare x app_users; tok uuid;
begin
  select * into x from app_users where u=pu and p=crypt(pp,p);
  if not found then return null; end if;
  delete from app_sessions where expires_at < now();
  insert into app_sessions(u) values(x.u) returning token into tok;
  return json_build_object('u',x.u,'n',x.n,'r',x.r,'cl',x.cl,'period',x.period,'token',tok);
end $$;

create or replace function _session(pt uuid) returns app_users
language plpgsql security definer set search_path=public,extensions as $$
declare x app_users;
begin
  select a.* into x from app_users a join app_sessions s on s.u=a.u
  where s.token=pt and s.expires_at>now();
  return x;
end $$;

revoke execute on function _session(uuid) from public, anon, authenticated;

create or replace function app_get_data(pt uuid) returns json
language plpgsql security definer set search_path=public,extensions as $$
declare me app_users; ev json; wk json; us json;
begin
  me := _session(pt); if me.u is null then raise exception 'unauthorized'; end if;
  if me.r='a' then
    select coalesce(json_agg(json_build_object('u',u,'n',n,'r',r,'cl',cl,'period',period) order by n),'[]'::json) into us from app_users;
    select coalesce(json_agg(json_build_object('key',key,'uid',uid,'img',img)),'[]'::json) into ev from evidence;
    select coalesce(json_agg(json_build_object('key',key,'note',note,'ok',ok)),'[]'::json) into wk from weeks;
  else
    us := json_build_array(json_build_object('u',me.u,'n',me.n,'r',me.r,'cl',me.cl,'period',me.period));
    select coalesce(json_agg(json_build_object('key',key,'uid',uid,'img',img)),'[]'::json) into ev from evidence where uid=me.u;
    select coalesce(json_agg(json_build_object('key',key,'note',note,'ok',ok)),'[]'::json) into wk from weeks where split_part(key,'|',1)=me.u;
  end if;
  return json_build_object('users',us,'evidence',ev,'weeks',wk);
end $$;

create or replace function app_save_evidence(pt uuid,pk text,pimg text) returns void
language plpgsql security definer set search_path=public,extensions as $$
declare me app_users; owner text;
begin
  me := _session(pt); if me.u is null then raise exception 'unauthorized'; end if;
  owner := split_part(pk,'|',1);
  if me.r<>'a' and owner<>me.u then raise exception 'denied'; end if;
  insert into evidence(key,uid,img,updated_at) values(pk,owner,pimg,now())
  on conflict(key) do update set img=excluded.img,updated_at=now();
end $$;

create or replace function app_delete_evidence(pt uuid,pk text) returns void
language plpgsql security definer set search_path=public,extensions as $$
declare me app_users; owner text;
begin
  me := _session(pt); if me.u is null then raise exception 'unauthorized'; end if;
  owner := split_part(pk,'|',1);
  if me.r<>'a' and owner<>me.u then raise exception 'denied'; end if;
  delete from evidence where key=pk;
end $$;

create or replace function app_save_week(pt uuid,pk text,pnote text,pok boolean) returns void
language plpgsql security definer set search_path=public,extensions as $$
declare me app_users; owner text;
begin
  me := _session(pt); if me.u is null then raise exception 'unauthorized'; end if;
  if me.r<>'a' then raise exception 'denied'; end if;
  owner := split_part(pk,'|',1);
  insert into weeks(key,note,ok,updated_at) values(pk,coalesce(pnote,''),pok,now())
  on conflict(key) do update set note=excluded.note,ok=excluded.ok,updated_at=now();
end $$;

drop function if exists app_save_user(uuid,text,text,text,jsonb);
create or replace function app_save_user(pt uuid,tu text,tn text,tp text,tcl jsonb,tperiod text) returns void
language plpgsql security definer set search_path=public,extensions as $$
declare me app_users;
begin
  me := _session(pt); if me.u is null or me.r<>'a' then raise exception 'denied'; end if;
  if coalesce(btrim(tu),'')='' or coalesce(btrim(tn),'')='' then raise exception 'name and username are required'; end if;
  if position('|' in tu)>0 then raise exception 'username cannot contain |'; end if;
  insert into app_users(u,n,r,p,cl,period) values(tu,tn,'t',crypt(coalesce(tp,''),gen_salt('bf')),coalesce(tcl,'[]'::jsonb),coalesce(tperiod,'الصباحية'))
  on conflict(u) do update set n=excluded.n,cl=excluded.cl,period=excluded.period,p=case when tp is null or tp='' then app_users.p else crypt(tp,gen_salt('bf')) end where app_users.r='t';
end $$;

create or replace function app_del_user(pt uuid,tu text) returns void
language plpgsql security definer set search_path=public,extensions as $$
declare me app_users;
begin
  me := _session(pt); if me.u is null or me.r<>'a' then raise exception 'denied'; end if;
  if not exists(select 1 from app_users where u=tu and r='t') then return; end if;
  delete from evidence where uid=tu; delete from weeks where split_part(key,'|',1)=tu; delete from app_users where u=tu and r='t';
end $$;

create or replace function app_logout(pt uuid) returns void
language sql security definer set search_path=public,extensions as $$ delete from app_sessions where token=pt $$;

-- Initial administrator. Change this password after the first login.
insert into app_users(u,n,r,p,cl) values('admin','مدير المدرسة','a',extensions.crypt('ChangeMe123',extensions.gen_salt('bf')),'[]') on conflict(u) do nothing;

-- Optional cleanup if the old insecure policies/functions existed.
drop function if exists _auth(text,text);
drop function if exists app_users(text,text);
drop function if exists app_save_user(text,text,text,text,text,jsonb);
drop function if exists app_del_user(text,text,text);
