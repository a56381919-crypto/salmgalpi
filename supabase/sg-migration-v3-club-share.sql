-- 삶,갈피 · Supabase 스키마 v3 — 모임 초대 코드 공유·참여
-- 적용 대상: 프로젝트 nwvnwhucpfjuplectnij (sg_ 전용). 기존 테이블(studies, hy_*, mt_*)과 다른 서비스에는 손대지 않는다.
-- 여러 번 실행해도 안전(재실행 가능). 어떤 계정의 sg_user_state 행도 이 파일에서 수정/삭제하지 않는다.
--   (특히 `전미경` 계정 id c9a0c1e0-6b69-4071-9bc6-4219c7cc6900 의 상태는 그대로 보존된다.)
--
-- 핵심 원칙
--  · club_snapshot 에는 모임 이름·연도와 모임 도서의 기본 서지 정보·일정(날짜·분량)만 담는다.
--    방장의 개인 메모(note)·별점·독서 상태·감독·질문·나눔 기록·다른 모임의 책은 절대 담지 않는다.
--  · progress_snapshot 에는 공유 도서의 상태(reading/done/todo)·현재 쪽/전체 쪽·진행률·갱신 시각만 담는다.
--    개인 메모·감상·다른 책장은 절대 담지 않는다.
--  · 공유는 기본 꺼짐(false). 방장이 켤 때만 6자리 초대 코드가 생기고, 코드로만 찾을 수 있다(전체 검색 없음).

-- 1. 공유 모임 -----------------------------------------------------------------------------
create table if not exists public.sg_shared_clubs (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references public.sg_users(id) on delete cascade,
  club_id text not null,
  invite_code text not null unique,
  club_snapshot jsonb not null default '{}'::jsonb,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  snapshot_updated_at timestamptz not null default now(),
  unique (owner_user_id, club_id)
);

-- 2. 공유 모임 멤버와 진행 상태 ------------------------------------------------------------
create table if not exists public.sg_shared_club_members (
  shared_club_id uuid not null references public.sg_shared_clubs(id) on delete cascade,
  user_id uuid not null references public.sg_users(id) on delete cascade,
  display_name text not null default '',
  role text not null default 'member' check (role in ('owner','member')),
  progress_snapshot jsonb not null default '{}'::jsonb,
  joined_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (shared_club_id, user_id)
);
create index if not exists sg_shared_clubs_owner_idx on public.sg_shared_clubs (owner_user_id);
create index if not exists sg_shared_club_members_user_idx on public.sg_shared_club_members (user_id);

-- 3. RLS + 권한: anon/authenticated 는 전부 차단 (service_role 만 접근) ---------------------
alter table public.sg_shared_clubs enable row level security;
alter table public.sg_shared_club_members enable row level security;

revoke all on public.sg_shared_clubs from anon, authenticated;
revoke all on public.sg_shared_club_members from anon, authenticated;

grant all on public.sg_shared_clubs to service_role;
grant all on public.sg_shared_club_members to service_role;

drop policy if exists sg_shared_clubs_service_all on public.sg_shared_clubs;
create policy sg_shared_clubs_service_all on public.sg_shared_clubs
  for all to service_role using (true) with check (true);
drop policy if exists sg_shared_club_members_service_all on public.sg_shared_club_members;
create policy sg_shared_club_members_service_all on public.sg_shared_club_members
  for all to service_role using (true) with check (true);

-- 4. 초대 코드 · 로컬 모임 id 도우미 --------------------------------------------------------
--    헷갈리는 0/O/1/I 를 뺀 32글자(영문 대문자 24 + 숫자 8) × 6자리.
create or replace function public.sg_share_random_code()
returns text
language plpgsql
volatile
set search_path = public, extensions
as $$
declare
  v_chars constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_bytes bytea := extensions.gen_random_bytes(12);
  v_out text := '';
  i int;
begin
  for i in 0..5 loop
    v_out := v_out || substr(v_chars, (get_byte(v_bytes, i) % 32) + 1, 1);
  end loop;
  return v_out;
end $$;

create or replace function public.sg_share_normalize_code(p_code text)
returns text
language sql
immutable
set search_path = public
as $$
  select upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'))
$$;

-- 참여자 앱의 로컬 모임 id(클라이언트의 club.id): 'sh' + shared_club uuid 앞 12자리 16진수
create or replace function public.sg_share_local_club_id(p_share_id uuid)
returns text
language sql
immutable
set search_path = public
as $$
  select 'sh' || substr(replace(p_share_id::text, '-', ''), 1, 12)
$$;

-- 5. 방장 기록 → 공유 스냅샷 (모임 이름·연도 + 모임 도서의 서지 정보·일정만) -----------------
create OR REPLACE function public.sg_share_snapshot_from_state(p_data jsonb, p_club_id text)
returns jsonb
language plpgsql
immutable
set search_path = public
as $$
declare
  v_club jsonb;
  v_books jsonb := '[]'::jsonb;
  v_sorted jsonb := '[]'::jsonb;
  v_b jsonb; v_l jsonb; v_link jsonb;
  v_pages int; v_cover text;
begin
  if p_data is null or jsonb_typeof(p_data->'clubs') <> 'array' then return null; end if;
  select e into v_club from jsonb_array_elements(p_data->'clubs') e
    where e->>'id' = p_club_id limit 1;
  if v_club is null then return null; end if;

  for v_b in select value from jsonb_array_elements(
      case when jsonb_typeof(p_data->'books') = 'array' then p_data->'books' else '[]'::jsonb end) loop
    if jsonb_typeof(v_b) <> 'object' then continue; end if;
    v_link := null;
    for v_l in select value from jsonb_array_elements(
        case when jsonb_typeof(v_b->'links') = 'array' then v_b->'links' else '[]'::jsonb end) loop
      if jsonb_typeof(v_l) = 'object' and v_l->>'club' = p_club_id then v_link := v_l; exit; end if;
    end loop;
    if v_link is null then continue; end if;

    v_pages := case when coalesce(v_b->>'pages', '') ~ '^[0-9]+$' then (v_b->>'pages')::int else 0 end;
    -- 표지는 원격 URL 또는 같은 출처 상대경로(covers/...)만 공유한다. data: URL 은 용량이 커서 제외.
    v_cover := coalesce(v_b->>'cover', '');
    if not (v_cover like 'https://%' or v_cover like 'http://%'
            or v_cover ~ '^covers/[a-z0-9-]+\.(jpg|jpeg|png|webp)$') then
      v_cover := '';
    end if;

    v_books := v_books || jsonb_build_array(jsonb_build_object(
      'id', coalesce(v_b->>'id', ''),
      'title', coalesce(v_b->>'title', ''),
      'author', coalesce(v_b->>'author', ''),
      'publisher', coalesce(v_b->>'publisher', ''),
      'isbn', coalesce(v_b->>'isbn', ''),
      'cover', v_cover,
      'pages', v_pages,
      'date', coalesce(v_link->>'date', ''),
      'portion', coalesce(v_link->>'portion', '')
    ));
  end loop;

  select coalesce(jsonb_agg(x order by coalesce(nullif(x->>'date', ''), '9999-12-31'), x->>'title'), '[]'::jsonb)
    into v_sorted
    from jsonb_array_elements(v_books) x;

  return jsonb_build_object(
    'name', coalesce(v_club->>'name', ''),
    'year', case when coalesce(v_club->>'year', '') ~ '^[0-9]+$' then (v_club->>'year')::int else null end,
    'books', v_sorted
  );
end $$;

-- 6. 사용자 기록 → 진행 스냅샷 (스냅샷에 있는 도서 id 만 · 상태/쪽/진행률뿐) -----------------
create or replace function public.sg_share_progress_from_state(p_data jsonb, p_snapshot jsonb)
returns jsonb
language plpgsql
stable
set search_path = public
as $$
declare
  v_out jsonb := '{}'::jsonb;
  v_sb jsonb; v_b jsonb;
  v_status text; v_page int; v_pages int; v_pct int;
  v_now text := to_char(now() at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
begin
  for v_sb in select value from jsonb_array_elements(
      case when jsonb_typeof(p_snapshot->'books') = 'array' then p_snapshot->'books' else '[]'::jsonb end) loop
    if coalesce(v_sb->>'id', '') = '' then continue; end if;
    v_b := null;
    select e into v_b from jsonb_array_elements(
        case when jsonb_typeof(p_data->'books') = 'array' then p_data->'books' else '[]'::jsonb end) e
      where e->>'id' = v_sb->>'id' limit 1;
    v_pages := case when coalesce(v_b->>'pages', '') ~ '^[0-9]+$' then (v_b->>'pages')::int else 0 end;
    if v_pages = 0 and coalesce(v_sb->>'pages', '') ~ '^[0-9]+$' then v_pages := (v_sb->>'pages')::int; end if;
    v_page := case when coalesce(v_b->>'page', '') ~ '^[0-9]+$' then (v_b->>'page')::int else 0 end;
    v_status := case when v_b is null then 'todo'
                     when v_b->>'status' in ('todo', 'reading', 'done') then v_b->>'status'
                     else 'todo' end;
    if v_status = 'done' then v_pct := 100;
    elsif v_pages > 0 then v_pct := greatest(0, least(100, round(v_page::numeric / v_pages * 100)))::int;
    else v_pct := 0; end if;
    v_out := v_out || jsonb_build_object(v_sb->>'id', jsonb_build_object(
      'status', v_status, 'page', v_page, 'pages', v_pages, 'pct', v_pct, 'updated_at', v_now));
  end loop;
  return jsonb_build_object('books', v_out, 'updated_at', v_now);
end $$;

-- 7. 기록이 저장될 때마다: 방장 공유 스냅샷 갱신 + 내 멤버십 진행 상태 갱신 ------------------
create or replace function public.sg_share_sync_after_save(p_uid uuid)
returns void
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_state jsonb;
  v_sh record;
  v_snap jsonb;
  v_prog jsonb;
begin
  if p_uid is null then return; end if;
  select data into v_state from public.sg_user_state where user_id = p_uid;
  if v_state is null then return; end if;

  -- (1) 내가 방장인 공유 모임: 모임이 사라졌으면 공유 삭제, 일정·도서가 바뀐 경우에만 스냅샷 갱신
  for v_sh in select * from public.sg_shared_clubs where owner_user_id = p_uid loop
    v_snap := public.sg_share_snapshot_from_state(v_state, v_sh.club_id);
    if v_snap is null then
      delete from public.sg_shared_clubs where id = v_sh.id;
    elsif v_snap is distinct from v_sh.club_snapshot then
      update public.sg_shared_clubs
         set club_snapshot = v_snap, snapshot_updated_at = now(), updated_at = now()
       where id = v_sh.id;
    end if;
  end loop;

  -- (2) 내가 속한 모든 공유 모임(방장 포함): 진행 상태 갱신
  for v_sh in select m.shared_club_id, s.club_snapshot
                 from public.sg_shared_club_members m
                 join public.sg_shared_clubs s on s.id = m.shared_club_id
                where m.user_id = p_uid loop
    v_prog := public.sg_share_progress_from_state(v_state, v_sh.club_snapshot);
    update public.sg_shared_club_members
       set progress_snapshot = v_prog, updated_at = now()
     where shared_club_id = v_sh.shared_club_id and user_id = p_uid;
  end loop;
end $$;

-- 8. 공유 스냅샷을 참여자의 기록에 안전 병합 (개인 기록 보존 · 중복 없음) --------------------
--    · 모임: 로컬 id(p_local_cid)로 추가/갱신하고 share{id, role, clubId, snapAt} 표시를 붙인다.
--    · 책: 같은 id 가 있으면 개인 기록(상태·쪽·별점·메모·감상·질문·나눔)은 그대로 두고,
--          빈 서지 정보만 채우고 이 모임 링크(날짜·분량)만 갱신/추가한다.
create or replace function public.sg_share_merge_into_state(p_state jsonb, p_share public.sg_shared_clubs, p_local_cid text)
returns jsonb
language plpgsql
stable
set search_path = public
as $$
declare
  v_clubs jsonb := coalesce(case when jsonb_typeof(p_state->'clubs') = 'array' then p_state->'clubs' end, '[]'::jsonb);
  v_books jsonb := coalesce(case when jsonb_typeof(p_state->'books') = 'array' then p_state->'books' end, '[]'::jsonb);
  v_snap jsonb := coalesce(p_share.club_snapshot, '{}'::jsonb);
  v_club jsonb; v_sb jsonb; v_b jsonb; v_l jsonb;
  v_links jsonb; v_newlinks jsonb; v_found boolean;
  v_year jsonb;
  v_share_tag jsonb;
begin
  -- 모임
  v_club := null;
  select e into v_club from jsonb_array_elements(v_clubs) e
    where e->>'id' = p_local_cid
       or (jsonb_typeof(e->'share') = 'object' and e->'share'->>'id' = p_share.id::text)
    limit 1;
  if v_club is null then
    v_club := jsonb_build_object(
      'id', p_local_cid,
      'name', coalesce(nullif(v_snap->>'name', ''), '모임'),
      'year', case when v_snap->'year' is not null and jsonb_typeof(v_snap->'year') = 'number'
                   then v_snap->'year' else to_jsonb(extract(year from now())::int) end);
  end if;
  if coalesce(v_snap->>'name', '') <> '' then
    v_club := jsonb_set(v_club, '{name}', to_jsonb(v_snap->>'name'), true);
  end if;
  v_year := v_snap->'year';
  if v_year is not null and jsonb_typeof(v_year) = 'number' then
    v_club := jsonb_set(v_club, '{year}', v_year, true);
  end if;
  v_share_tag := jsonb_build_object(
    'id', p_share.id::text,
    'role', 'member',
    'clubId', p_share.club_id,
    'snapAt', to_jsonb(coalesce(p_share.snapshot_updated_at, p_share.updated_at)));
  v_club := jsonb_set(v_club, '{share}', v_share_tag, true);

  if exists (select 1 from jsonb_array_elements(v_clubs) e where e->>'id' = p_local_cid) then
    v_clubs := (select coalesce(jsonb_agg(case when e->>'id' = p_local_cid then v_club else e end order by ord), '[]'::jsonb)
                  from jsonb_array_elements(v_clubs) with ordinality as t(e, ord));
  else
    v_clubs := v_clubs || jsonb_build_array(v_club);
  end if;

  -- 책
  for v_sb in select value from jsonb_array_elements(
      case when jsonb_typeof(v_snap->'books') = 'array' then v_snap->'books' else '[]'::jsonb end) loop
    if coalesce(v_sb->>'id', '') = '' then continue; end if;
    v_b := null;
    select e into v_b from jsonb_array_elements(v_books) e where e->>'id' = v_sb->>'id' limit 1;

    if v_b is null then
      v_b := jsonb_build_object(
        'id', v_sb->>'id',
        'title', coalesce(v_sb->>'title', ''),
        'author', coalesce(v_sb->>'author', ''),
        'publisher', coalesce(v_sb->>'publisher', ''),
        'isbn', coalesce(v_sb->>'isbn', ''),
        'status', 'todo',
        'pages', case when coalesce(v_sb->>'pages', '') ~ '^[0-9]+$' then (v_sb->>'pages')::int else 0 end,
        'page', 0,
        'doneDate', '',
        'cover', coalesce(v_sb->>'cover', ''),
        'note', '',
        'rating', 0,
        'color', (hashtext(v_sb->>'id') & 2147483647) % 7,
        'links', jsonb_build_array(jsonb_build_object(
          'club', p_local_cid,
          'date', coalesce(v_sb->>'date', ''),
          'portion', coalesce(v_sb->>'portion', ''),
          'question', '', 'submitted', false, 'attended', false, 'discussion', '')));
      v_books := v_books || jsonb_build_array(v_b);
    else
      -- 빈 서지 정보만 채운다(개인 기록은 건드리지 않음)
      if btrim(coalesce(v_b->>'author', '')) = '' and coalesce(v_sb->>'author', '') <> '' then
        v_b := jsonb_set(v_b, '{author}', to_jsonb(v_sb->>'author'), true);
      end if;
      if btrim(coalesce(v_b->>'publisher', '')) = '' and coalesce(v_sb->>'publisher', '') <> '' then
        v_b := jsonb_set(v_b, '{publisher}', to_jsonb(v_sb->>'publisher'), true);
      end if;
      if btrim(coalesce(v_b->>'isbn', '')) = '' and coalesce(v_sb->>'isbn', '') <> '' then
        v_b := jsonb_set(v_b, '{isbn}', to_jsonb(v_sb->>'isbn'), true);
      end if;
      if btrim(coalesce(v_b->>'cover', '')) = '' and coalesce(v_sb->>'cover', '') <> '' then
        v_b := jsonb_set(v_b, '{cover}', to_jsonb(v_sb->>'cover'), true);
      end if;
      if (coalesce(v_b->>'pages', '0') !~ '^[0-9]+$' or (v_b->>'pages')::int = 0)
         and coalesce(v_sb->>'pages', '') ~ '^[0-9]+$' and (v_sb->>'pages')::int > 0 then
        v_b := jsonb_set(v_b, '{pages}', to_jsonb((v_sb->>'pages')::int), true);
      end if;
      -- 이 모임 링크: 날짜·분량만 최신 스냅샷 기준으로 맞추고, 질문·제출·참석·나눔 기록은 유지
      v_links := case when jsonb_typeof(v_b->'links') = 'array' then v_b->'links' else '[]'::jsonb end;
      v_newlinks := '[]'::jsonb;
      v_found := false;
      for v_l in select value from jsonb_array_elements(v_links) loop
        if jsonb_typeof(v_l) = 'object' and v_l->>'club' = p_local_cid then
          v_found := true;
          v_l := jsonb_set(v_l, '{date}', to_jsonb(coalesce(nullif(v_sb->>'date', ''), coalesce(v_l->>'date', ''))), true);
          v_l := jsonb_set(v_l, '{portion}', to_jsonb(coalesce(nullif(v_sb->>'portion', ''), coalesce(v_l->>'portion', ''))), true);
        end if;
        v_newlinks := v_newlinks || jsonb_build_array(v_l);
      end loop;
      if not v_found then
        v_newlinks := v_newlinks || jsonb_build_array(jsonb_build_object(
          'club', p_local_cid,
          'date', coalesce(v_sb->>'date', ''),
          'portion', coalesce(v_sb->>'portion', ''),
          'question', '', 'submitted', false, 'attended', false, 'discussion', ''));
      end if;
      v_b := jsonb_set(v_b, '{links}', v_newlinks, true);
      v_books := (select coalesce(jsonb_agg(case when e->>'id' = v_sb->>'id' then v_b else e end order by ord), '[]'::jsonb)
                    from jsonb_array_elements(v_books) with ordinality as t(e, ord));
    end if;
  end loop;

  return jsonb_build_object(
    'demo', case when jsonb_typeof(p_state->'demo') = 'boolean' then p_state->'demo' else 'false'::jsonb end,
    'goals', case when jsonb_typeof(p_state->'goals') = 'object' then p_state->'goals' else '{}'::jsonb end,
    'clubs', v_clubs,
    'books', v_books
  );
end $$;

-- 9. 멤버 목록 JSON (이름·역할·진행 상태만 · 개인 기록 없음) ---------------------------------
create or replace function public.sg_share_members_json(p_share_id uuid, p_viewer uuid)
returns jsonb
language sql
stable
set search_path = public
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'display_name', m.display_name,
      'role', m.role,
      'is_self', m.user_id = p_viewer,
      'joined_at', m.joined_at,
      'updated_at', m.updated_at,
      'progress', m.progress_snapshot
    ) order by case when m.role = 'owner' then 0 else 1 end, m.joined_at), '[]'::jsonb)
    from public.sg_shared_club_members m
   where m.shared_club_id = p_share_id
$$;

-- 10. 공유 모임 JSON (참여자용 · invite_code 는 방장에게만) ----------------------------------
create or replace function public.sg_share_json(p_share public.sg_shared_clubs, p_viewer uuid, p_for_owner boolean, p_include_code boolean)
returns jsonb
language sql
stable
set search_path = public
as $$
  select jsonb_build_object(
    'id', p_share.id,
    'club_id', p_share.club_id,
    'invite_code', case when p_include_code then to_jsonb(p_share.invite_code) else 'null'::jsonb end,
    'is_active', p_share.is_active,
    'updated_at', p_share.updated_at,
    'snapshot_updated_at', p_share.snapshot_updated_at,
    'snapshot', p_share.club_snapshot,
    'members', public.sg_share_members_json(p_share.id, p_viewer),
    'local_club_id', case when p_for_owner then null else public.sg_share_local_club_id(p_share.id) end
  )
$$;

-- 11. 목록: 내가 방장인 공유 모임 + 내가 참여 중인 공유 모임 ----------------------------------
create or replace function public.sg_share_list(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_name text;
  v_owned jsonb := '[]'::jsonb;
  v_joined jsonb := '[]'::jsonb;
  v_row public.sg_shared_clubs;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select username into v_name from public.sg_users where id = v_uid;

  for v_row in select * from public.sg_shared_clubs where owner_user_id = v_uid order by created_at loop
    v_owned := v_owned || jsonb_build_array(public.sg_share_json(v_row, v_uid, true, true));
  end loop;

  for v_row in select s.* from public.sg_shared_club_members m
                 join public.sg_shared_clubs s on s.id = m.shared_club_id
                where m.user_id = v_uid and m.role = 'member'
                order by m.joined_at loop
    v_joined := v_joined || jsonb_build_array(public.sg_share_json(v_row, v_uid, false, false));
  end loop;

  return jsonb_build_object('ok', true, 'username', v_name, 'owned', v_owned, 'joined', v_joined);
end $$;

-- 12. 공유 켜기 / 코드 재발급 / 끄기 --------------------------------------------------------
create or replace function public.sg_share_enable(p_token text, p_club_id text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_club_id text := btrim(coalesce(p_club_id, ''));
  v_name text;
  v_state jsonb;
  v_snap jsonb;
  v_share public.sg_shared_clubs;
  v_code text;
  v_old public.sg_shared_clubs;
  i int;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select data into v_state from public.sg_user_state where user_id = v_uid;
  v_snap := public.sg_share_snapshot_from_state(v_state, v_club_id);
  if v_snap is null then return jsonb_build_object('ok', false, 'code', 'club_not_found'); end if;
  select username into v_name from public.sg_users where id = v_uid;

  for i in 1..30 loop
    v_code := public.sg_share_random_code();
    exit when not exists (select 1 from public.sg_shared_clubs where invite_code = v_code);
  end loop;

  select * into v_old from public.sg_shared_clubs where owner_user_id = v_uid and club_id = v_club_id;
  if v_old.id is not null then
    update public.sg_shared_clubs
       set invite_code = v_code, is_active = true, club_snapshot = v_snap,
           snapshot_updated_at = now(), updated_at = now()
     where id = v_old.id
     returning * into v_share;
  else
    insert into public.sg_shared_clubs (owner_user_id, club_id, invite_code, club_snapshot, is_active, snapshot_updated_at)
    values (v_uid, v_club_id, v_code, v_snap, true, now())
    returning * into v_share;
  end if;

  insert into public.sg_shared_club_members (shared_club_id, user_id, display_name, role, progress_snapshot)
  values (v_share.id, v_uid, coalesce(v_name, ''), 'owner', public.sg_share_progress_from_state(v_state, v_snap))
  on conflict (shared_club_id, user_id) do update
    set display_name = excluded.display_name, role = 'owner',
        progress_snapshot = excluded.progress_snapshot, updated_at = now();

  return jsonb_build_object('ok', true, 'share', public.sg_share_json(v_share, v_uid, true, true));
end $$;

create or replace function public.sg_share_refresh_code(p_token text, p_club_id text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_club_id text := btrim(coalesce(p_club_id, ''));
  v_share public.sg_shared_clubs;
  v_code text;
  i int;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select * into v_share from public.sg_shared_clubs where owner_user_id = v_uid and club_id = v_club_id;
  if v_share.id is null then return jsonb_build_object('ok', false, 'code', 'not_shared'); end if;
  if v_share.is_active is not true then return jsonb_build_object('ok', false, 'code', 'not_active'); end if;

  for i in 1..30 loop
    v_code := public.sg_share_random_code();
    exit when not exists (select 1 from public.sg_shared_clubs where invite_code = v_code);
  end loop;
  update public.sg_shared_clubs
     set invite_code = v_code, updated_at = now()
   where id = v_share.id
   returning * into v_share;

  return jsonb_build_object('ok', true, 'share', public.sg_share_json(v_share, v_uid, true, true));
end $$;

create or replace function public.sg_share_disable(p_token text, p_club_id text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_club_id text := btrim(coalesce(p_club_id, ''));
  v_id uuid;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select id into v_id from public.sg_shared_clubs where owner_user_id = v_uid and club_id = v_club_id;
  if v_id is null then return jsonb_build_object('ok', true, 'already_off', true); end if;
  update public.sg_shared_clubs set is_active = false, updated_at = now() where id = v_id;
  return jsonb_build_object('ok', true);
end $$;

-- 13. 초대 코드 미리보기 (방장 개인정보·메모 없음) -----------------------------------------
--     코드는 대소문자·공백·기호를 무시하고 정규화한다. 꺼진 모임은 'not_found' 로만 응답한다.
create or replace function public.sg_share_preview(p_token text, p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_code text := public.sg_share_normalize_code(p_code);
  v_share public.sg_shared_clubs;
  v_books jsonb;
  v_schedule jsonb := '[]'::jsonb;
  v_book jsonb;
  v_members int := 0;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  if length(v_code) <> 6 or v_code !~ '^[A-HJ-NP-Z2-9]{6}$' then
    return jsonb_build_object('ok', false, 'code', 'bad_code');
  end if;
  select * into v_share from public.sg_shared_clubs where invite_code = v_code and is_active = true;
  if v_share.id is null then return jsonb_build_object('ok', false, 'code', 'not_found'); end if;

  v_books := case when jsonb_typeof(v_share.club_snapshot->'books') = 'array' then v_share.club_snapshot->'books' else '[]'::jsonb end;
  for v_book in select value from jsonb_array_elements(v_books) loop
    if coalesce(v_book->>'date', '') <> '' then
      v_schedule := v_schedule || jsonb_build_array(jsonb_build_object(
        'date', v_book->>'date', 'title', coalesce(v_book->>'title', ''), 'portion', coalesce(v_book->>'portion', '')));
    end if;
  end loop;
  select count(*) into v_members from public.sg_shared_club_members where shared_club_id = v_share.id;

  return jsonb_build_object('ok', true, 'preview', jsonb_build_object(
    'share_id', v_share.id,
    'name', coalesce(v_share.club_snapshot->>'name', ''),
    'year', v_share.club_snapshot->'year',
    'book_count', jsonb_array_length(v_books),
    'member_count', v_members,
    'schedule', v_schedule,
    'is_owner', v_share.owner_user_id = v_uid,
    'already_member', exists (select 1 from public.sg_shared_club_members m
                               where m.shared_club_id = v_share.id and m.user_id = v_uid),
    'local_club_id', public.sg_share_local_club_id(v_share.id)
  ));
end $$;

-- 14. 참여하기: 멤버 등록 + 내 기록에 모임·도서 안전 병합 ------------------------------------
create or replace function public.sg_share_join(p_token text, p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_name text;
  v_code text := public.sg_share_normalize_code(p_code);
  v_share public.sg_shared_clubs;
  v_local text;
  v_state jsonb;
  v_new jsonb;
  v_upd timestamptz;
  v_already boolean;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  if length(v_code) <> 6 or v_code !~ '^[A-HJ-NP-Z2-9]{6}$' then
    return jsonb_build_object('ok', false, 'code', 'bad_code');
  end if;
  select * into v_share from public.sg_shared_clubs where invite_code = v_code and is_active = true;
  if v_share.id is null then return jsonb_build_object('ok', false, 'code', 'not_found'); end if;
  if v_share.owner_user_id = v_uid then return jsonb_build_object('ok', false, 'code', 'is_owner'); end if;

  select username into v_name from public.sg_users where id = v_uid;
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, public.sg_empty_state(), now())
  on conflict (user_id) do nothing;
  select data into v_state from public.sg_user_state where user_id = v_uid;

  v_already := exists (select 1 from public.sg_shared_club_members where shared_club_id = v_share.id and user_id = v_uid);
  insert into public.sg_shared_club_members (shared_club_id, user_id, display_name, role, progress_snapshot)
  values (v_share.id, v_uid, coalesce(v_name, ''), 'member', '{}'::jsonb)
  on conflict (shared_club_id, user_id) do update set display_name = excluded.display_name, updated_at = now();
  if not v_already then
    update public.sg_shared_club_members set joined_at = now() where shared_club_id = v_share.id and user_id = v_uid;
  end if;

  v_local := public.sg_share_local_club_id(v_share.id);
  v_new := public.sg_share_merge_into_state(v_state, v_share, v_local);
  if length(v_new::text) > 4000000 then return jsonb_build_object('ok', false, 'code', 'too_large'); end if;
  update public.sg_user_state set data = v_new, updated_at = now() where user_id = v_uid returning updated_at into v_upd;

  perform public.sg_share_sync_after_save(v_uid);
  select * into v_share from public.sg_shared_clubs where id = v_share.id;

  return jsonb_build_object('ok', true, 'already', v_already,
    'share', public.sg_share_json(v_share, v_uid, false, false),
    'data', v_new, 'updated_at', v_upd);
end $$;

-- 15. 방장 업데이트 반영(참여자): 최신 스냅샷을 내 기록에 다시 병합 -------------------------
create or replace function public.sg_share_pull(p_token text, p_share_id text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_share public.sg_shared_clubs;
  v_member public.sg_shared_club_members;
  v_state jsonb;
  v_new jsonb;
  v_upd timestamptz;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select * into v_share from public.sg_shared_clubs where id::text = btrim(coalesce(p_share_id, ''));
  if v_share.id is null then return jsonb_build_object('ok', false, 'code', 'not_found'); end if;
  select * into v_member from public.sg_shared_club_members where shared_club_id = v_share.id and user_id = v_uid;
  if v_member.user_id is null or v_member.role <> 'member' then return jsonb_build_object('ok', false, 'code', 'forbidden'); end if;
  if v_share.is_active is not true then return jsonb_build_object('ok', false, 'code', 'share_off'); end if;

  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, public.sg_empty_state(), now())
  on conflict (user_id) do nothing;
  select data into v_state from public.sg_user_state where user_id = v_uid;
  v_new := public.sg_share_merge_into_state(v_state, v_share, public.sg_share_local_club_id(v_share.id));
  if length(v_new::text) > 4000000 then return jsonb_build_object('ok', false, 'code', 'too_large'); end if;
  update public.sg_user_state set data = v_new, updated_at = now() where user_id = v_uid returning updated_at into v_upd;
  perform public.sg_share_sync_after_save(v_uid);
  select * into v_share from public.sg_shared_clubs where id = v_share.id;

  return jsonb_build_object('ok', true, 'data', v_new, 'updated_at', v_upd,
    'share', public.sg_share_json(v_share, v_uid, false, false));
end $$;

-- 16. 나가기(참여자): 공유 멤버십만 해제. 내 책과 개인 기록은 그대로 남는다 ------------------
create or replace function public.sg_share_leave(p_token text, p_share_id text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_member public.sg_shared_club_members;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select * into v_member from public.sg_shared_club_members
    where shared_club_id::text = btrim(coalesce(p_share_id, '')) and user_id = v_uid;
  if v_member.shared_club_id is null then return jsonb_build_object('ok', true, 'already', true); end if;
  if v_member.role = 'owner' then return jsonb_build_object('ok', false, 'code', 'owner_use_disable'); end if;
  delete from public.sg_shared_club_members where shared_club_id = v_member.shared_club_id and user_id = v_uid;
  return jsonb_build_object('ok', true);
end $$;

-- 17. 기록 저장 RPC 재정의: 저장 직후 공유 스냅샷·진행 상태를 자동으로 맞춘다 ----------------
create or replace function public.sg_state_save(p_token text, p_data jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_clean jsonb;
  v_upd timestamptz;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object'
     or jsonb_typeof(p_data->'books') <> 'array'
     or jsonb_typeof(p_data->'clubs') <> 'array'
     or jsonb_typeof(p_data->'goals') <> 'object' then
    return jsonb_build_object('ok', false, 'code', 'bad_data');
  end if;
  if length(p_data::text) > 4000000 then
    return jsonb_build_object('ok', false, 'code', 'too_large');
  end if;
  v_clean := jsonb_build_object(
    'demo', case when jsonb_typeof(p_data->'demo') = 'boolean' then p_data->'demo' else 'false'::jsonb end,
    'goals', p_data->'goals',
    'clubs', p_data->'clubs',
    'books', p_data->'books'
  );
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, v_clean, now())
  on conflict (user_id) do update set data = excluded.data, updated_at = now()
  returning updated_at into v_upd;
  perform public.sg_share_sync_after_save(v_uid);
  return jsonb_build_object('ok', true, 'updated_at', v_upd);
end $$;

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
  perform public.sg_share_sync_after_save(v_uid);
  v_ac := jsonb_array_length(v_merged->'clubs');
  v_ab := jsonb_array_length(v_merged->'books');
  return jsonb_build_object('ok', true, 'data', v_merged, 'updated_at', v_upd,
    'added_clubs', greatest(0, v_ac - v_bc), 'added_books', greatest(0, v_ab - v_bb));
end $$;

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
  perform public.sg_share_sync_after_save(v_uid);
  v_ac := jsonb_array_length(v_merged->'clubs');
  v_ab := jsonb_array_length(v_merged->'books');
  return jsonb_build_object('ok', true, 'data', v_merged, 'updated_at', v_upd,
    'added_clubs', greatest(0, v_ac - v_bc), 'added_books', greatest(0, v_ab - v_bb));
end $$;

-- 18. 함수 실행 권한: service_role 만 --------------------------------------------------------
do $$
declare
  fn text;
begin
  foreach fn in array array[
    'public.sg_share_random_code()',
    'public.sg_share_normalize_code(text)',
    'public.sg_share_local_club_id(uuid)',
    'public.sg_share_snapshot_from_state(jsonb,text)',
    'public.sg_share_progress_from_state(jsonb,jsonb)',
    'public.sg_share_sync_after_save(uuid)',
    'public.sg_share_merge_into_state(jsonb,public.sg_shared_clubs,text)',
    'public.sg_share_members_json(uuid,uuid)',
    'public.sg_share_json(public.sg_shared_clubs,uuid,boolean,boolean)',
    'public.sg_share_list(text)',
    'public.sg_share_enable(text,text)',
    'public.sg_share_refresh_code(text,text)',
    'public.sg_share_disable(text,text)',
    'public.sg_share_preview(text,text)',
    'public.sg_share_join(text,text)',
    'public.sg_share_pull(text,text)',
    'public.sg_share_leave(text,text)',
    'public.sg_state_save(text,jsonb)',
    'public.sg_state_merge(text,jsonb)',
    'public.sg_state_merge_seed(text)'
  ] loop
    execute 'revoke all on function ' || fn || ' from public, anon, authenticated';
    execute 'grant execute on function ' || fn || ' to service_role';
  end loop;
end $$;

notify pgrst, 'reload schema';
