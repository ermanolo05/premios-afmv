-- PREMIOS AFMV · esquema actualizado para 11 categorías y finalistas preseleccionados.
create extension if not exists pgcrypto with schema extensions;
create table if not exists public.afmv_participants(id text primary key,display_name text not null unique,voter_code_hash text not null unique,active boolean not null default true);
create table if not exists public.afmv_submissions(id bigint generated always as identity primary key,participant_id text not null references public.afmv_participants(id),is_test boolean not null default false);
alter table public.afmv_submissions add column if not exists id bigint generated always as identity;
alter table public.afmv_submissions drop constraint if exists afmv_submissions_pkey;
alter table public.afmv_submissions add constraint afmv_submissions_pkey primary key(id);
alter table public.afmv_submissions add column if not exists is_test boolean not null default false;
create table if not exists public.afmv_votes(id bigint generated always as identity primary key,category_index integer not null,nominee text not null,is_test boolean not null default false);
alter table public.afmv_votes add column if not exists is_test boolean not null default false;
alter table public.afmv_votes drop constraint if exists afmv_votes_category_index_check;
alter table public.afmv_votes add constraint afmv_votes_category_index_check check(category_index between 0 and 10);
create table if not exists public.afmv_settings(setting_key text primary key,setting_value text not null);
create table if not exists public.afmv_finalists(category_index integer not null check(category_index between 0 and 10),nominee text not null,primary key(category_index,nominee));
insert into public.afmv_finalists(category_index,nominee) values
(0,'Alejandro'),(0,'Álvaro'),(0,'Joserra'),
(1,'Álvaro'),(1,'Joserra'),(1,'Marcos H'),
(2,'Álvaro'),(2,'Joserra'),(2,'Manolo'),(2,'Marcos H'),
(3,'Álvaro'),(3,'Joserra'),(3,'Manolo'),(3,'Marcos H'),
(4,'Álvaro'),(4,'Joserra'),(4,'Marcos E'),(4,'Marcos H'),
(5,'Álvaro'),(5,'Joserra'),(5,'Marcos H'),
(6,'Álvaro'),(6,'Manolo'),(6,'Marcos H'),
(7,'Álvaro'),(7,'Jorge'),(7,'Marcos H'),
(8,'Álvaro'),(8,'Jorge'),(8,'Joserra'),(8,'Manolo'),(8,'Marcos H'),
(9,'Marcos E + Joserra'),(9,'Manolo + Marcos H'),(9,'Joserra + Álvaro'),(9,'Marcos E + Yiyerus'),
(10,'Álvaro'),(10,'Joserra'),(10,'Manolo'),(10,'Marcos H')
on conflict do nothing;
alter table public.afmv_participants enable row level security;
alter table public.afmv_submissions enable row level security;
alter table public.afmv_votes enable row level security;
alter table public.afmv_settings enable row level security;
alter table public.afmv_finalists enable row level security;
revoke all on public.afmv_participants,public.afmv_submissions,public.afmv_votes,public.afmv_settings,public.afmv_finalists from anon,authenticated;

create or replace function public.cast_afmv_ballot(p_voter_code text,p_display_name text,p_ballot jsonb)
returns void language plpgsql security definer set search_path=public,extensions as $$
declare v_participant public.afmv_participants%rowtype; v_item jsonb; v_category integer; v_nominee text; v_count integer;
begin
 if coalesce((select setting_value from public.afmv_settings where setting_key='voting_open'),'false')<>'true' then raise exception 'voting_closed'; end if;
 if jsonb_typeof(p_ballot)<>'array' or jsonb_array_length(p_ballot)<>11 then raise exception 'invalid_ballot'; end if;
 select * into v_participant from public.afmv_participants where voter_code_hash=encode(extensions.digest(upper(trim(p_voter_code)),'sha256'),'hex') and active=true;
 if not found then raise exception 'invalid_voter_code'; end if;
 if v_participant.display_name<>p_display_name then raise exception 'participant_code_mismatch'; end if;
 if v_participant.id<>'test-afmv-2026' and exists(select 1 from public.afmv_submissions where participant_id=v_participant.id) then raise exception 'already_voted'; end if;
 select count(distinct (x->>'category_index')::integer) into v_count from jsonb_array_elements(p_ballot) x;
 if v_count<>11 then raise exception 'invalid_categories'; end if;
 for v_item in select * from jsonb_array_elements(p_ballot) loop
  v_category:=(v_item->>'category_index')::integer; v_nominee:=v_item->>'nominee';
  if v_category<0 or v_category>10 then raise exception 'invalid_category'; end if;
  if position(v_participant.display_name in v_nominee)>0 then raise exception 'self_vote_not_allowed'; end if;
  if not exists(select 1 from public.afmv_finalists where category_index=v_category and nominee=v_nominee) then raise exception 'invalid_nominee'; end if;
 end loop;
 insert into public.afmv_submissions(participant_id,is_test) values(v_participant.id,v_participant.id='test-afmv-2026');
 insert into public.afmv_votes(category_index,nominee,is_test) select (x->>'category_index')::integer,x->>'nominee',v_participant.id='test-afmv-2026' from jsonb_array_elements(p_ballot) x;
end; $$;
revoke all on function public.cast_afmv_ballot(text,text,jsonb) from public;
grant execute on function public.cast_afmv_ballot(text,text,jsonb) to anon,authenticated;

create or replace function public.afmv_admin_dashboard(p_admin_key text)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_hash text; v_results jsonb; v_submissions integer; v_participants integer; v_open boolean;
begin
 v_hash:=(select setting_value from public.afmv_settings where setting_key='admin_key_hash');
 if v_hash is null or encode(extensions.digest(p_admin_key,'sha256'),'hex')<>v_hash then return jsonb_build_object('ok',false); end if;
 select count(*) into v_submissions from public.afmv_submissions where is_test=false;
 select count(*) into v_participants from public.afmv_participants where active=true;
 select coalesce(setting_value,'false')='true' into v_open from public.afmv_settings where setting_key='voting_open';
 select coalesce(jsonb_agg(jsonb_build_object('category_index',category_index,'nominee',nominee,'votes',votes) order by category_index,votes desc,nominee),'[]'::jsonb) into v_results from (select category_index,nominee,count(*)::integer votes from public.afmv_votes where is_test=false group by category_index,nominee) s;
 return jsonb_build_object('ok',true,'submissions',v_submissions,'participants',v_participants,'voting_open',coalesce(v_open,false),'results',v_results);
end; $$;
revoke all on function public.afmv_admin_dashboard(text) from public;
grant execute on function public.afmv_admin_dashboard(text) to anon,authenticated;

create or replace function public.afmv_set_voting(p_admin_key text,p_is_open boolean)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_hash text;
begin
 v_hash:=(select setting_value from public.afmv_settings where setting_key='admin_key_hash');
 if v_hash is null or encode(extensions.digest(p_admin_key,'sha256'),'hex')<>v_hash then return jsonb_build_object('ok',false); end if;
 insert into public.afmv_settings(setting_key,setting_value) values('voting_open',p_is_open::text) on conflict(setting_key) do update set setting_value=excluded.setting_value;
 return jsonb_build_object('ok',true,'voting_open',p_is_open);
end; $$;
revoke all on function public.afmv_set_voting(text,boolean) from public;
grant execute on function public.afmv_set_voting(text,boolean) to anon,authenticated;
