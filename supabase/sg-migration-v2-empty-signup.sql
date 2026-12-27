-- 삶,갈피 · Supabase 스키마 v2 — 신규 가입은 빈 책장으로 시작,
-- 2027 독서모임 일정(4개 모임 · 49권)은 `전미경` 계정 전용으로만 불러올 수 있게 한다.
-- 적용 대상: 프로젝트 nwvnwhucpfjuplectnij (sg_ 전용). 기존 테이블(studies, hy_*, mt_*)과 다른 서비스에는 손대지 않는다.
-- 여러 번 실행해도 안전(재실행 가능). 어떤 계정의 sg_user_state 행도 이 파일에서 수정/삭제하지 않는다.
--   (특히 `전미경` 계정 id c9a0c1e0-6b69-4071-9bc6-4219c7cc6900 의 상태는 그대로 보존된다.)

-- 1. 빈 책장 기본 상태 (앱의 빈 상태 스키마 {demo, goals, clubs, books}와 같음) -------------
create or replace function public.sg_empty_state()
returns jsonb
language sql
immutable
set search_path = public
as $sgnone$
  select '{"demo":false,"goals":{},"clubs":[],"books":[]}'::jsonb
$sgnone$;

-- 2. 회원가입: 새 계정은 빈 책장으로 시작한다 ------------------------------------------------
--    (v1에서는 sg_seed_state()로 4개 모임 · 49권이 자동으로 들어갔다.)
create or replace function public.sg_auth_signup(p_username text, p_password text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_name text := lower(btrim(coalesce(p_username, '')));
  v_pw text := coalesce(p_password, '');
  v_id uuid;
  v_token text;
  v_exp timestamptz := now() + interval '60 days';
begin
  if v_name !~ '^[가-힣a-z0-9]{2,20}$' then
    return jsonb_build_object('ok', false, 'code', 'bad_username');
  end if;
  if length(v_pw) < 4 or length(v_pw) > 100 then
    return jsonb_build_object('ok', false, 'code', 'bad_password');
  end if;
  if exists (select 1 from public.sg_users where username = v_name) then
    return jsonb_build_object('ok', false, 'code', 'username_taken');
  end if;
  begin
    insert into public.sg_users (username, password_hash)
    values (v_name, extensions.crypt(v_pw, extensions.gen_salt('bf', 10)))
    returning id into v_id;
  exception when unique_violation then
    return jsonb_build_object('ok', false, 'code', 'username_taken');
  end;
  -- 새 계정은 빈 책장으로 시작한다. 2027 독서모임 일정은 전미경 계정에만 있다.
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_id, public.sg_empty_state(), now());
  v_token := encode(extensions.gen_random_bytes(32), 'hex');
  insert into public.sg_sessions (token_hash, user_id, expires_at)
  values (encode(extensions.digest(v_token, 'sha256'), 'hex'), v_id, v_exp);
  return jsonb_build_object('ok', true, 'token', v_token, 'username', v_name, 'expires_at', v_exp, 'seeded', false);
end $$;

-- 3. 기록 읽기: 상태 행이 없을 때도 빈 책장으로 새로 만든다 ---------------------------------
create or replace function public.sg_state_get(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_data jsonb;
  v_upd timestamptz;
  v_name text;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  -- 상태 행이 없으면 빈 책장으로 새로 만든다(기본 일정을 넣지 않음).
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, public.sg_empty_state(), now())
  on conflict (user_id) do nothing;
  select data, updated_at into v_data, v_upd from public.sg_user_state where user_id = v_uid;
  select username into v_name from public.sg_users where id = v_uid;
  return jsonb_build_object('ok', true, 'username', v_name, 'data', v_data, 'updated_at', v_upd);
end $$;

-- 4. 기기 기록 안전 병합: 상태 행이 없는 계정의 기본값도 빈 책장(전미경만 기본 일정) -----------
create or replace function public.sg_state_merge(p_token text, p_data jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_name text;
  v_row public.sg_user_state;
  v_base jsonb;
  v_merged jsonb;
  v_upd timestamptz;
  v_bc int; v_bb int; v_ac int; v_ab int;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object' then
    return jsonb_build_object('ok', false, 'code', 'bad_data');
  end if;
  select username into v_name from public.sg_users where id = v_uid;
  select * into v_row from public.sg_user_state where user_id = v_uid;
  -- 상태 행이 없을 때는 전미경 계정만 기본 일정으로 시작하고, 다른 계정은 빈 책장으로 시작한다.
  v_base := coalesce(v_row.data, case when v_name = '전미경' then public.sg_seed_state() else public.sg_empty_state() end);
  v_bc := jsonb_array_length(case when jsonb_typeof(v_base->'clubs') = 'array' then v_base->'clubs' else '[]'::jsonb end);
  v_bb := jsonb_array_length(case when jsonb_typeof(v_base->'books') = 'array' then v_base->'books' else '[]'::jsonb end);
  v_merged := public.sg_merge_state(v_base, p_data);
  if length(v_merged::text) > 4000000 then
    return jsonb_build_object('ok', false, 'code', 'too_large');
  end if;
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, v_merged, now())
  on conflict (user_id) do update set data = excluded.data, updated_at = now()
  returning updated_at into v_upd;
  v_ac := jsonb_array_length(v_merged->'clubs');
  v_ab := jsonb_array_length(v_merged->'books');
  return jsonb_build_object('ok', true, 'data', v_merged, 'updated_at', v_upd,
    'added_clubs', greatest(0, v_ac - v_bc), 'added_books', greatest(0, v_ab - v_bb));
end $$;

-- 5. 2027 독서모임 일정 불러오기: `전미경` 계정 전용 (다른 계정은 forbidden) -------------------
create or replace function public.sg_state_merge_seed(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_name text;
  v_row public.sg_user_state;
  v_base jsonb;
  v_seed jsonb := public.sg_seed_state();
  v_merged jsonb;
  v_upd timestamptz;
  v_bc int; v_bb int; v_ac int; v_ab int;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  -- 2027 독서모임 기본 일정은 전미경 계정의 개인 일정이다. 다른 계정에는 절대 내려주지 않는다.
  select username into v_name from public.sg_users where id = v_uid;
  if v_name is distinct from '전미경' then
    return jsonb_build_object('ok', false, 'code', 'forbidden');
  end if;
  select * into v_row from public.sg_user_state where user_id = v_uid;
  v_base := coalesce(v_row.data, '{}'::jsonb);
  v_bc := jsonb_array_length(case when jsonb_typeof(v_base->'clubs') = 'array' then v_base->'clubs' else '[]'::jsonb end);
  v_bb := jsonb_array_length(case when jsonb_typeof(v_base->'books') = 'array' then v_base->'books' else '[]'::jsonb end);
  v_merged := public.sg_merge_state(v_base, v_seed);
  if length(v_merged::text) > 4000000 then
    return jsonb_build_object('ok', false, 'code', 'too_large');
  end if;
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, v_merged, now())
  on conflict (user_id) do update set data = excluded.data, updated_at = now()
  returning updated_at into v_upd;
  v_ac := jsonb_array_length(v_merged->'clubs');
  v_ab := jsonb_array_length(v_merged->'books');
  return jsonb_build_object('ok', true, 'data', v_merged, 'updated_at', v_upd,
    'added_clubs', greatest(0, v_ac - v_bc), 'added_books', greatest(0, v_ab - v_bb));
end $$;

-- 6. 함수 실행 권한: service_role 만 --------------------------------------------------------
do $$
declare
  fn text;
begin
  foreach fn in array array[
    'public.sg_empty_state()',
    'public.sg_seed_state()',
    'public.sg_auth_user(text)',
    'public.sg_auth_me(text)',
    'public.sg_auth_signup(text,text)',
    'public.sg_auth_login(text,text)',
    'public.sg_auth_logout(text)',
    'public.sg_change_password(text,text,text)',
    'public.sg_state_get(text)',
    'public.sg_state_save(text,jsonb)',
    'public.sg_merge_state(jsonb,jsonb)',
    'public.sg_state_merge(text,jsonb)',
    'public.sg_state_merge_seed(text)'
  ] loop
    execute 'revoke all on function ' || fn || ' from public, anon, authenticated';
    execute 'grant execute on function ' || fn || ' to service_role';
  end loop;
end $$;

notify pgrst, 'reload schema';
