-- تحديث آمن (لا يمس البيانات): شغّله في Supabase → SQL Editor إذا كان مشروعك منفّذ مسبقًا.
-- يصلح: (1) حذف/قراءة بيانات معلم اسمه يحتوي % أو _  (2) تحقق الاسم/اسم المستخدم  (3) حماية _session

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
