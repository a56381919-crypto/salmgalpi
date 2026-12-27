-- 삶,갈피 · Supabase 스키마 v1 (sg_ 전용)
-- 기존 테이블(studies, hy_*, mt_* 등)과 완전히 분리된 sg_ 접두사 객체만 만든다.
-- 모든 접근은 Vercel 서버리스 함수(service_role)에서만 하고, anon/authenticated 는 아무 권한도 주지 않는다.
-- 여러 번 실행해도 안전(재실행 가능).

-- 0. 확장 (이미 있으면 그대로) --------------------------------------------------
create extension if not exists pgcrypto with schema extensions;

-- 1. 사용자 계정 ---------------------------------------------------------------
create table if not exists public.sg_users (
  id uuid primary key default gen_random_uuid(),
  username text not null unique,
  password_hash text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. 세션 (토큰은 SHA-256 해시로만 저장) ---------------------------------------
create table if not exists public.sg_sessions (
  token_hash text primary key,
  user_id uuid not null references public.sg_users(id) on delete cascade,
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  expires_at timestamptz not null
);
create index if not exists sg_sessions_user_idx on public.sg_sessions (user_id);

-- 3. 사용자별 독서 기록 상태 (기존 index.html 의 data 구조 {demo, goals, clubs, books}) --
create table if not exists public.sg_user_state (
  user_id uuid primary key references public.sg_users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 4. RLS + 권한: anon/authenticated 는 전부 차단 (service_role 만 접근) ----------
alter table public.sg_users enable row level security;
alter table public.sg_sessions enable row level security;
alter table public.sg_user_state enable row level security;

revoke all on public.sg_users from anon, authenticated;
revoke all on public.sg_sessions from anon, authenticated;
revoke all on public.sg_user_state from anon, authenticated;

grant usage on schema public to service_role;
grant all on public.sg_users to service_role;
grant all on public.sg_sessions to service_role;
grant all on public.sg_user_state to service_role;

-- 5. 2027 독서모임 기본 일정 (3개 모임 · 48회) --------------------------------
-- 나무 다단계 모임 (시즌9) 12회 + 한국사 1년과정 상반기 연구모임 12회
-- + Mama Bear Project (2027) 24회. 처음 가입할 때(빈 상태) 이 일정으로 시작한다.
create or replace function public.sg_seed_state()
returns jsonb
language sql
immutable
set search_path = public
as $sgseed$
  select $sgjson${
  "demo": false,
  "goals": {
    "2026": 30,
    "2027": 30
  },
  "clubs": [
    {
      "id": "clubnamu9",
      "name": "나무 다단계 모임 (시즌9)",
      "year": 2027
    },
    {
      "id": "clubkorea2027",
      "name": "한국사 1년과정 상반기 연구모임",
      "year": 2027
    },
    {
      "id": "clubmamabear2027",
      "name": "Mama Bear Project (2027)",
      "year": 2027,
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31"
    },
    {
      "id": "clubsupteacher2027",
      "name": "숲티처 모임",
      "year": 2027
    }
  ],
  "books": [
    {
      "id": "namu01",
      "title": "사랑의 학교 1",
      "author": "E.데아미치스",
      "publisher": "창비",
      "isbn": "",
      "status": "todo",
      "pages": 208,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-01.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 1회",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-01-05",
          "portion": "1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu02",
      "title": "옹주의 결혼식",
      "author": "최나미",
      "publisher": "푸른숲주니어",
      "isbn": "",
      "status": "todo",
      "pages": 176,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-02.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 2회",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-01-19",
          "portion": "2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu03",
      "title": "별 (1/2)",
      "author": "알퐁소 도데",
      "publisher": "비룡소",
      "isbn": "",
      "status": "todo",
      "pages": 268,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-03.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 3회\n처음~126쪽: <코르니유 영감님의 비밀>, <스캥씨의 염소>, <세자의 죽음>",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-02-02",
          "portion": "3회 · 처음~126쪽 <코르니유 영감님의 비밀>, <스캥씨의 염소>, <세자의 죽음>",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu04",
      "title": "별 (2/2)",
      "author": "알퐁소 도데",
      "publisher": "비룡소",
      "isbn": "",
      "status": "todo",
      "pages": 268,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-03.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 4회\n127쪽~끝: <두 여인숙>, <마지막 모임>, <팥집>",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-02-23",
          "portion": "4회 · 127쪽~끝 <두 여인숙>, <마지막 모임>, <팥집>",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu05",
      "title": "안네의 일기",
      "author": "안네 프랑크",
      "publisher": "지경사",
      "isbn": "",
      "status": "todo",
      "pages": 217,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-04.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 5회",
      "rating": 0,
      "color": 3,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-03-09",
          "portion": "5회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu06",
      "title": "갈매기의 꿈",
      "author": "리처드 바크",
      "publisher": "나무 옆 의자",
      "isbn": "",
      "status": "todo",
      "pages": 160,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-05.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 6회",
      "rating": 0,
      "color": 4,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-03-23",
          "portion": "6회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu07",
      "title": "난중일기",
      "author": "이순신",
      "publisher": "파란자전거",
      "isbn": "",
      "status": "todo",
      "pages": 167,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-06.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 7회",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-04-13",
          "portion": "7회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu08",
      "title": "톰 소여의 모험",
      "author": "마크 트웨인",
      "publisher": "시공주니어",
      "isbn": "",
      "status": "todo",
      "pages": 371,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-07.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 8회",
      "rating": 0,
      "color": 6,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-04-27",
          "portion": "8회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu09",
      "title": "오 헨리 단편선 (1/2)",
      "author": "오 헨리",
      "publisher": "인디북",
      "isbn": "",
      "status": "todo",
      "pages": 207,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-08.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 9회",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-05-11",
          "portion": "9회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu10",
      "title": "오 헨리 단편선 (2/2)",
      "author": "오 헨리",
      "publisher": "인디북",
      "isbn": "",
      "status": "todo",
      "pages": 207,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-08.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 10회",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-05-25",
          "portion": "10회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu11",
      "title": "80일간의 세계일주",
      "author": "쥘 베른",
      "publisher": "시공주니어",
      "isbn": "",
      "status": "todo",
      "pages": 170,
      "page": 0,
      "doneDate": "",
      "cover": "covers/namu-09.jpg",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 11회",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-06-08",
          "portion": "11회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "namu12",
      "title": "글쓰기 모임",
      "author": "",
      "publisher": "",
      "isbn": "",
      "status": "todo",
      "pages": 0,
      "page": 0,
      "doneDate": "",
      "cover": "",
      "note": "나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · 12회",
      "rating": 0,
      "color": 3,
      "links": [
        {
          "club": "clubnamu9",
          "date": "2027-06-22",
          "portion": "12회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor01",
      "title": "어린이를 위한 역사의 쓸모 1",
      "author": "최태성",
      "publisher": "다산어린이",
      "isbn": "9791130692661",
      "status": "todo",
      "pages": 208,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-01.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n1회차 · 2026.12.29(화) 저녁 8:20 온라인 Zoom\nA그룹(리더 조선미): 오은수, 이정옥, 전미경, 전은정, 하지정",
      "rating": 0,
      "color": 4,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2026-12-29",
          "portion": "1회차 · 20:20 Zoom · A그룹(리더 조선미)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor02",
      "title": "고래 233마리",
      "author": "곽재식",
      "publisher": "주니어김영사",
      "isbn": "9788934944539",
      "status": "todo",
      "pages": 212,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-02.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n2회차 · 2027.01.12(화) 저녁 8:20 온라인 Zoom\nC그룹(리더 송정희): 이지영, 오은수, 임선영, 전미경",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-01-12",
          "portion": "2회차 · 20:20 Zoom · C그룹(리더 송정희)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor03",
      "title": "한국사 편지 1 (1/2)",
      "author": "박은봉",
      "publisher": "책과함께어린이",
      "isbn": "9788991221444",
      "status": "todo",
      "pages": 216,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-03.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n3회차 · 2027.01.26(화) 저녁 8:20 온라인 Zoom\nA그룹(리더 조선미): 전미경, 조미선, 조소연, 하지정, 박수미",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-01-26",
          "portion": "3회차 · 20:20 Zoom · A그룹(리더 조선미)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor04",
      "title": "나는 비단길로 간다",
      "author": "이현",
      "publisher": "푸른숲주니어",
      "isbn": "9788971846841",
      "status": "todo",
      "pages": 204,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-04.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n4회차 · 2027.02.16(화) 저녁 8:20 온라인 Zoom\n★ B그룹(리더 전미경): 김단비, 송정희, 이정옥, 조소연",
      "rating": 0,
      "color": 6,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-02-16",
          "portion": "4회차 · 20:20 Zoom · ★B그룹(전미경 리더)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor05",
      "title": "한국사 편지 1 (2/2)",
      "author": "박은봉",
      "publisher": "책과함께어린이",
      "isbn": "9788991221444",
      "status": "todo",
      "pages": 216,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-03.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n5회차 · 2027.03.02(화) 저녁 8:20 온라인 Zoom\nA그룹(리더 조선미): 김단비, 송정희, 원태경, 전미경, 하지정",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-03-02",
          "portion": "5회차 · 20:20 Zoom · A그룹(리더 조선미)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor06",
      "title": "어린이를 위한 역사의 쓸모 2",
      "author": "최태성",
      "publisher": "다산어린이",
      "isbn": "9791130693651",
      "status": "todo",
      "pages": 212,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-05.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n6회차 · 2027.03.16(화) 저녁 8:20 온라인 Zoom\nB그룹(리더 김단비): 오은수, 전미경, 조소연, 서수연",
      "rating": 0,
      "color": 4,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-03-16",
          "portion": "6회차 · 20:20 Zoom · B그룹(리더 김단비)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor07",
      "title": "한국사 편지 2 (1/2)",
      "author": "박은봉",
      "publisher": "책과함께어린이",
      "isbn": "9788991221451",
      "status": "todo",
      "pages": 220,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-06.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n7회차 · 2027.04.06(화) 저녁 8:20 온라인 Zoom\nB그룹(리더 송정희): 이은경, 전미경, 조미선, 박수미",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-04-06",
          "portion": "7회차 · 20:20 Zoom · B그룹(리더 송정희)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor08",
      "title": "마음으로 새기는 글자, 직지",
      "author": "조경희",
      "publisher": "개암나무",
      "isbn": "9788968306020",
      "status": "todo",
      "pages": 176,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-07.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n8회차 · 2027.04.20(화) 저녁 8:20 온라인 Zoom\n★ C그룹(리더 전미경): 이지영, 원태경, 전은정, 조소연",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-04-20",
          "portion": "8회차 · 20:20 Zoom · ★C그룹(전미경 리더)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor09",
      "title": "첩자가 된 아이",
      "author": "김남중",
      "publisher": "푸른숲주니어",
      "isbn": "9788971846704",
      "status": "todo",
      "pages": 200,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-08.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n9회차 · 2027.05.04(화) 저녁 8:20 온라인 Zoom\nB그룹(리더 조미선): 이은경, 이정옥, 전미경, 서수연",
      "rating": 0,
      "color": 3,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-05-04",
          "portion": "9회차 · 20:20 Zoom · B그룹(리더 조미선)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor10",
      "title": "한국사 편지 2 (2/2)",
      "author": "박은봉",
      "publisher": "책과함께어린이",
      "isbn": "9788991221451",
      "status": "todo",
      "pages": 220,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-06.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n10회차 · 2027.05.18(화) 저녁 8:20 온라인 Zoom\nC그룹(리더 전은정): 오은수, 원태경, 전미경, 조미선",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-05-18",
          "portion": "10회차 · 20:20 Zoom · C그룹(리더 전은정)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor11",
      "title": "붉은 보자기",
      "author": "윤소희",
      "publisher": "파랑새",
      "isbn": "9788961558723",
      "status": "todo",
      "pages": 168,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-09.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n11회차 · 2027.06.01(화) 저녁 8:20 온라인 Zoom\nB그룹(리더 하지정): 임선영, 전미경, 전은정, 서수연",
      "rating": 0,
      "color": 6,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-06-01",
          "portion": "11회차 · 20:20 Zoom · B그룹(리더 하지정)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "kor12",
      "title": "조광조와 나뭇잎 글씨",
      "author": "김영주",
      "publisher": "푸른숲주니어",
      "isbn": "9791156750796",
      "status": "todo",
      "pages": 120,
      "page": 0,
      "doneDate": "",
      "cover": "covers/kor-10.jpg",
      "note": "인문고전독서지도사협회 · 한국사 1년과정 상반기 연구모임\n12회차 · 2027.06.15(화) 저녁 8:20 온라인 Zoom\nA그룹(리더 조선미): 이지영, 이은경, 이정옥, 임선영, 전미경",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubkorea2027",
          "date": "2027-06-15",
          "portion": "12회차 · 20:20 Zoom · A그룹(리더 조선미)",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama01",
      "title": "죄를 말하다 (1/3)",
      "author": "팀 켈러",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 268,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-01.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n1회 · 죄를 말하다 (1/3) · 2027.01.22(금)",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-01-22",
          "portion": "1회 · 전체 3회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama02",
      "title": "죄를 말하다 (2/3)",
      "author": "팀 켈러",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 268,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-01.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n2회 · 죄를 말하다 (2/3) · 2027.02.05(금)",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-02-05",
          "portion": "2회 · 전체 3회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama03",
      "title": "죄를 말하다 (3/3)",
      "author": "팀 켈러",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 268,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-01.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n3회 · 죄를 말하다 (3/3) · 2027.02.19(금)",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-02-19",
          "portion": "3회 · 전체 3회 중 3회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama04",
      "title": "순전한 기독교 (1/2)",
      "author": "C.S. 루이스",
      "publisher": "홍성사",
      "isbn": "",
      "status": "todo",
      "pages": 352,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-02.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n4회 · 순전한 기독교 (1/2) · 2027.03.05(금)",
      "rating": 0,
      "color": 3,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-03-05",
          "portion": "4회 · 전체 2회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama05",
      "title": "순전한 기독교 (2/2)",
      "author": "C.S. 루이스",
      "publisher": "홍성사",
      "isbn": "",
      "status": "todo",
      "pages": 352,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-02.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n5회 · 순전한 기독교 (2/2) · 2027.03.19(금)",
      "rating": 0,
      "color": 4,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-03-19",
          "portion": "5회 · 전체 2회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama06",
      "title": "예수는 역사다 (1/3)",
      "author": "리 스트로벨",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 448,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-03.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n6회 · 예수는 역사다 (1/3) · 2027.04.02(금)",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-04-02",
          "portion": "6회 · 전체 3회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama07",
      "title": "예수는 역사다 (2/3)",
      "author": "리 스트로벨",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 448,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-03.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n7회 · 예수는 역사다 (2/3) · 2027.04.16(금)",
      "rating": 0,
      "color": 6,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-04-16",
          "portion": "7회 · 전체 3회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama08",
      "title": "예수는 역사다 (3/3)",
      "author": "리 스트로벨",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 448,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-03.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n8회 · 예수는 역사다 (3/3) · 2027.05.07(금)",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-05-07",
          "portion": "8회 · 전체 3회 중 3회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama09",
      "title": "멋진 신세계 (1/2)",
      "author": "올더스 헉슬리",
      "publisher": "소담출판사",
      "isbn": "",
      "status": "todo",
      "pages": 400,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-04.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n9회 · 멋진 신세계 (1/2) · 2027.05.21(금)",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-05-21",
          "portion": "9회 · 전체 2회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama10",
      "title": "멋진 신세계 (2/2)",
      "author": "올더스 헉슬리",
      "publisher": "소담출판사",
      "isbn": "",
      "status": "todo",
      "pages": 400,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-04.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n10회 · 멋진 신세계 (2/2) · 2027.06.04(금)",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-06-04",
          "portion": "10회 · 전체 2회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama11",
      "title": "답이 되는 기독교 (1/3)",
      "author": "팀 켈러",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 424,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-05.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n11회 · 답이 되는 기독교 (1/3) · 2027.06.18(금)",
      "rating": 0,
      "color": 3,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-06-18",
          "portion": "11회 · 전체 3회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama12",
      "title": "답이 되는 기독교 (2/3)",
      "author": "팀 켈러",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 424,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-05.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n12회 · 답이 되는 기독교 (2/3) · 2027.07.02(금)",
      "rating": 0,
      "color": 4,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-07-02",
          "portion": "12회 · 전체 3회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama13",
      "title": "답이 되는 기독교 (3/3)",
      "author": "팀 켈러",
      "publisher": "두란노",
      "isbn": "",
      "status": "todo",
      "pages": 424,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-05.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n13회 · 답이 되는 기독교 (3/3) · 2027.07.16(금)",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-07-16",
          "portion": "13회 · 전체 3회 중 3회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama14",
      "title": "1984 (1/2)",
      "author": "조지 오웰",
      "publisher": "더클래식",
      "isbn": "",
      "status": "todo",
      "pages": 388,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-06.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n14회 · 1984 (1/2) · 2027.08.06(금)",
      "rating": 0,
      "color": 6,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-08-06",
          "portion": "14회 · 전체 2회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama15",
      "title": "1984 (2/2)",
      "author": "조지 오웰",
      "publisher": "더클래식",
      "isbn": "",
      "status": "todo",
      "pages": 388,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-06.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n15회 · 1984 (2/2) · 2027.08.20(금)",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-08-20",
          "portion": "15회 · 전체 2회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama16",
      "title": "만들어진 신 (1/4)",
      "author": "리처드 도킨스",
      "publisher": "김영사",
      "isbn": "",
      "status": "todo",
      "pages": 604,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-07.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n16회 · 만들어진 신 (1/4) · 2027.09.03(금)",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-09-03",
          "portion": "16회 · 전체 4회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama17",
      "title": "만들어진 신 (2/4)",
      "author": "리처드 도킨스",
      "publisher": "김영사",
      "isbn": "",
      "status": "todo",
      "pages": 604,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-07.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n17회 · 만들어진 신 (2/4) · 2027.09.17(금)",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-09-17",
          "portion": "17회 · 전체 4회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama18",
      "title": "만들어진 신 (3/4)",
      "author": "리처드 도킨스",
      "publisher": "김영사",
      "isbn": "",
      "status": "todo",
      "pages": 604,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-07.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n18회 · 만들어진 신 (3/4) · 2027.10.01(금)",
      "rating": 0,
      "color": 3,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-10-01",
          "portion": "18회 · 전체 4회 중 3회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama19",
      "title": "만들어진 신 (4/4)",
      "author": "리처드 도킨스",
      "publisher": "김영사",
      "isbn": "",
      "status": "todo",
      "pages": 604,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-07.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n19회 · 만들어진 신 (4/4) · 2027.10.15(금)",
      "rating": 0,
      "color": 4,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-10-15",
          "portion": "19회 · 전체 4회 중 4회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama20",
      "title": "리처드 도킨스, C. S. 루이스 그리고 삶의 의미",
      "author": "알리스터 맥그래스",
      "publisher": "템북",
      "isbn": "",
      "status": "todo",
      "pages": 144,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-08.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n20회 · 리처드 도킨스, C. S. 루이스 그리고 삶의 의미 · 2027.11.05(금)",
      "rating": 0,
      "color": 5,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-11-05",
          "portion": "20회 · 전체 1회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama21",
      "title": "도미니언 (1/4)",
      "author": "톰 홀랜드",
      "publisher": "책과함께",
      "isbn": "",
      "status": "todo",
      "pages": 856,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-09.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n21회 · 도미니언 (1/4) · 2027.11.19(금)",
      "rating": 0,
      "color": 6,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-11-19",
          "portion": "21회 · 전체 4회 중 1회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama22",
      "title": "도미니언 (2/4)",
      "author": "톰 홀랜드",
      "publisher": "책과함께",
      "isbn": "",
      "status": "todo",
      "pages": 856,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-09.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n22회 · 도미니언 (2/4) · 2027.12.03(금)",
      "rating": 0,
      "color": 0,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-12-03",
          "portion": "22회 · 전체 4회 중 2회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama23",
      "title": "도미니언 (3/4)",
      "author": "톰 홀랜드",
      "publisher": "책과함께",
      "isbn": "",
      "status": "todo",
      "pages": 856,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-09.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n23회 · 도미니언 (3/4) · 2027.12.17(금)",
      "rating": 0,
      "color": 1,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-12-17",
          "portion": "23회 · 전체 4회 중 3회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "mama24",
      "title": "도미니언 (4/4)",
      "author": "톰 홀랜드",
      "publisher": "책과함께",
      "isbn": "",
      "status": "todo",
      "pages": 856,
      "page": 0,
      "doneDate": "",
      "cover": "covers/mama-09.jpg",
      "note": "2027 CURRICULUM · 매월 첫째·셋째 금요일 | 9권 24회 | 2027.1.22 ~ 12.31\n24회 · 도미니언 (4/4) · 2027.12.31(금)",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubmamabear2027",
          "date": "2027-12-31",
          "portion": "24회 · 전체 4회 중 4회",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    },
    {
      "id": "sup01",
      "title": "습관이 영성이다",
      "author": "제임스 K. A. 스미스",
      "publisher": "비아토르",
      "isbn": "9791188255139",
      "status": "todo",
      "pages": 329,
      "page": 0,
      "doneDate": "",
      "cover": "covers/sup-01.jpg",
      "note": "숲티처 모임 · 2027.01.03(일)",
      "rating": 0,
      "color": 2,
      "links": [
        {
          "club": "clubsupteacher2027",
          "date": "2027-01-03",
          "portion": "",
          "question": "",
          "submitted": false,
          "attended": false,
          "discussion": ""
        }
      ]
    }
  ]
}$sgjson$::jsonb
$sgseed$;

-- 6. 내부 도우미: 세션 토큰 → 사용자 id (없거나 만료면 null) --------------------
create or replace function public.sg_auth_user(p_token text)
returns uuid
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_hash text := encode(extensions.digest(coalesce(btrim(p_token), ''), 'sha256'), 'hex');
  v_id uuid;
begin
  if p_token is null or length(btrim(p_token)) < 32 then return null; end if;
  select s.user_id into v_id
    from public.sg_sessions s
   where s.token_hash = v_hash
     and s.expires_at > now();
  if v_id is null then return null; end if;
  update public.sg_sessions set last_seen_at = now() where token_hash = v_hash;
  return v_id;
end $$;

create or replace function public.sg_auth_me(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_name text;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  select username into v_name from public.sg_users where id = v_uid;
  return jsonb_build_object('ok', true, 'username', v_name, 'user_id', v_uid);
end $$;

-- 7. 회원가입 · 로그인 · 로그아웃 · 비밀번호 변경 ------------------------------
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
  -- 처음 계정을 만들 때(빈 상태) 2027 독서모임 3개 모임 · 48회 일정을 자동으로 넣는다.
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_id, public.sg_seed_state(), now());
  v_token := encode(extensions.gen_random_bytes(32), 'hex');
  insert into public.sg_sessions (token_hash, user_id, expires_at)
  values (encode(extensions.digest(v_token, 'sha256'), 'hex'), v_id, v_exp);
  return jsonb_build_object('ok', true, 'token', v_token, 'username', v_name, 'expires_at', v_exp, 'seeded', true);
end $$;

create or replace function public.sg_auth_login(p_username text, p_password text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_name text := lower(btrim(coalesce(p_username, '')));
  v_pw text := coalesce(p_password, '');
  v_user public.sg_users;
  v_token text;
  v_exp timestamptz := now() + interval '60 days';
begin
  select * into v_user from public.sg_users where username = v_name;
  if v_user.id is null or extensions.crypt(v_pw, v_user.password_hash) <> v_user.password_hash then
    return jsonb_build_object('ok', false, 'code', 'invalid_credentials');
  end if;
  delete from public.sg_sessions where user_id = v_user.id and expires_at <= now();
  v_token := encode(extensions.gen_random_bytes(32), 'hex');
  insert into public.sg_sessions (token_hash, user_id, expires_at)
  values (encode(extensions.digest(v_token, 'sha256'), 'hex'), v_user.id, v_exp);
  return jsonb_build_object('ok', true, 'token', v_token, 'username', v_user.username, 'expires_at', v_exp);
end $$;

create or replace function public.sg_auth_logout(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
begin
  delete from public.sg_sessions
   where token_hash = encode(extensions.digest(coalesce(btrim(p_token), ''), 'sha256'), 'hex');
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.sg_change_password(p_token text, p_old text, p_new text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_user public.sg_users;
  v_new text := coalesce(p_new, '');
  v_hash text := encode(extensions.digest(coalesce(btrim(p_token), ''), 'sha256'), 'hex');
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
  if length(v_new) < 4 or length(v_new) > 100 then
    return jsonb_build_object('ok', false, 'code', 'bad_password');
  end if;
  select * into v_user from public.sg_users where id = v_uid;
  if extensions.crypt(coalesce(p_old, ''), v_user.password_hash) <> v_user.password_hash then
    return jsonb_build_object('ok', false, 'code', 'bad_old_password');
  end if;
  update public.sg_users
     set password_hash = extensions.crypt(v_new, extensions.gen_salt('bf', 10)), updated_at = now()
   where id = v_uid;
  -- 다른 기기의 세션은 로그아웃하고 현재 기기 세션만 남긴다.
  delete from public.sg_sessions where user_id = v_uid and token_hash <> v_hash;
  return jsonb_build_object('ok', true);
end $$;

-- 8. 기록 읽기 / 저장 ---------------------------------------------------------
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
  -- 상태 행이 없으면 기본 일정으로 새로 만든다(빈 상태로 시작하지 않음).
  insert into public.sg_user_state (user_id, data, updated_at)
  values (v_uid, public.sg_seed_state(), now())
  on conflict (user_id) do nothing;
  select data, updated_at into v_data, v_upd from public.sg_user_state where user_id = v_uid;
  select username into v_name from public.sg_users where id = v_uid;
  return jsonb_build_object('ok', true, 'username', v_name, 'data', v_data, 'updated_at', v_upd);
end $$;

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
  return jsonb_build_object('ok', true, 'updated_at', v_upd);
end $$;

-- 9. 안전 병합: 기존(p_base) 기록이 우선이고, 빠진 모임·책만 더한다. -------------
--  - 모임: 같은 id, 또는 같은 이름+연도면 중복으로 보고 추가하지 않는다(다른 id면 링크를 기존 id로 옮김).
--  - 책: 같은 id · ISBN · 제목+저자 · 같은 모임의 같은 날짜 링크 중 하나라도 겹치면
--        새로 만들지 않고 기존 책에 빠진 모임 링크만 합친다.
--  - 목표: 기존 연도 값이 우선, 없는 연도만 더한다.
create or replace function public.sg_merge_state(p_base jsonb, p_add jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_clubs jsonb := case when jsonb_typeof(p_base->'clubs') = 'array' then p_base->'clubs' else '[]'::jsonb end;
  v_books jsonb := case when jsonb_typeof(p_base->'books') = 'array' then p_base->'books' else '[]'::jsonb end;
  v_goals jsonb := case when jsonb_typeof(p_base->'goals') = 'object' then p_base->'goals' else '{}'::jsonb end;
  v_alias jsonb := '{}'::jsonb;
  v_c jsonb; v_b jsonb; v_l jsonb; v_match jsonb; v_merged jsonb;
  v_cid text; v_bid text; v_new_links jsonb; v_mlinks jsonb; v_match_id text;
begin
  -- 모임
  for v_c in select value from jsonb_array_elements(case when jsonb_typeof(p_add->'clubs') = 'array' then p_add->'clubs' else '[]'::jsonb end) loop
    if jsonb_typeof(v_c) <> 'object' then continue; end if;
    v_cid := coalesce(v_c->>'id', '');
    if v_cid = '' then continue; end if;
    if exists (select 1 from jsonb_array_elements(v_clubs) e where e->>'id' = v_cid) then continue; end if;
    select e into v_match from jsonb_array_elements(v_clubs) e
      where lower(btrim(coalesce(e->>'name', ''))) = lower(btrim(coalesce(v_c->>'name', '')))
        and coalesce(e->>'year', '') = coalesce(v_c->>'year', '')
      limit 1;
    if v_match is not null then
      v_alias := jsonb_set(v_alias, array[v_cid], to_jsonb(v_match->>'id'), true);
      continue;
    end if;
    v_clubs := v_clubs || jsonb_build_array(v_c);
  end loop;

  -- 책
  for v_b in select value from jsonb_array_elements(case when jsonb_typeof(p_add->'books') = 'array' then p_add->'books' else '[]'::jsonb end) loop
    if jsonb_typeof(v_b) <> 'object' then continue; end if;
    v_bid := coalesce(v_b->>'id', '');
    v_new_links := '[]'::jsonb;
    for v_l in select value from jsonb_array_elements(case when jsonb_typeof(v_b->'links') = 'array' then v_b->'links' else '[]'::jsonb end) loop
      if jsonb_typeof(v_l) <> 'object' then continue; end if;
      v_cid := coalesce(v_l->>'club', '');
      if v_alias ? v_cid then
        v_cid := v_alias->>v_cid;
        v_l := jsonb_set(v_l, '{club}', to_jsonb(v_cid), true);
      end if;
      if not exists (select 1 from jsonb_array_elements(v_clubs) e where e->>'id' = v_cid) then continue; end if;
      if exists (select 1 from jsonb_array_elements(v_new_links) e where e->>'club' = v_cid and coalesce(e->>'date', '') = coalesce(v_l->>'date', '')) then continue; end if;
      v_new_links := v_new_links || jsonb_build_array(v_l);
    end loop;
    v_b := jsonb_set(v_b, '{links}', v_new_links, true);

    v_match := null;
    if v_bid <> '' then
      select e into v_match from jsonb_array_elements(v_books) e where e->>'id' = v_bid limit 1;
    end if;
    if v_match is null and btrim(coalesce(v_b->>'isbn', '')) <> '' then
      select e into v_match from jsonb_array_elements(v_books) e
        where upper(btrim(coalesce(e->>'isbn', ''))) = upper(btrim(v_b->>'isbn')) limit 1;
    end if;
    if v_match is null then
      select e into v_match from jsonb_array_elements(v_books) e
        where regexp_replace(lower(coalesce(e->>'title', '')), '\s+', '', 'g') = regexp_replace(lower(coalesce(v_b->>'title', '')), '\s+', '', 'g')
          and regexp_replace(lower(coalesce(e->>'author', '')), '\s+', '', 'g') = regexp_replace(lower(coalesce(v_b->>'author', '')), '\s+', '', 'g')
        limit 1;
    end if;
    if v_match is null and jsonb_array_length(v_new_links) > 0 then
      select e into v_match from jsonb_array_elements(v_books) e
        where exists (
          select 1 from jsonb_array_elements(case when jsonb_typeof(e->'links') = 'array' then e->'links' else '[]'::jsonb end) el
          where exists (
            select 1 from jsonb_array_elements(v_new_links) nl
            where nl->>'club' = el->>'club' and coalesce(nl->>'date', '') <> '' and el->>'date' = nl->>'date'
          )
        )
        limit 1;
    end if;

    if v_match is not null then
      -- 기존 책 기록(상태·페이지·메모·별점·독서 기록)은 그대로 두고,
      -- 비어 있는 서지 정보(author·publisher·isbn·cover·pages)만 새 값으로 채운다(업그레이드 병합).
      v_merged := v_match;
      if btrim(coalesce(v_merged->>'author', '')) = '' and btrim(coalesce(v_b->>'author', '')) <> '' then
        v_merged := jsonb_set(v_merged, '{author}', to_jsonb(v_b->>'author'), true);
      end if;
      if btrim(coalesce(v_merged->>'publisher', '')) = '' and btrim(coalesce(v_b->>'publisher', '')) <> '' then
        v_merged := jsonb_set(v_merged, '{publisher}', to_jsonb(v_b->>'publisher'), true);
      end if;
      if btrim(coalesce(v_merged->>'isbn', '')) = '' and btrim(coalesce(v_b->>'isbn', '')) <> '' then
        v_merged := jsonb_set(v_merged, '{isbn}', to_jsonb(v_b->>'isbn'), true);
      end if;
      if btrim(coalesce(v_merged->>'cover', '')) = '' and btrim(coalesce(v_b->>'cover', '')) <> '' then
        v_merged := jsonb_set(v_merged, '{cover}', to_jsonb(v_b->>'cover'), true);
      end if;
      if coalesce(v_merged->>'pages', '0') ~ '^[0-9]+$' and (v_merged->>'pages')::int = 0
         and coalesce(v_b->>'pages', '0') ~ '^[0-9]+$' and (v_b->>'pages')::int > 0 then
        v_merged := jsonb_set(v_merged, '{pages}', to_jsonb((v_b->>'pages')::int), true);
      end if;
      -- 예전 시드의 제목 오타(80일의 세계일주)만 도서목록 제목으로 바로잡는다.
      if v_merged->>'title' = '80일의 세계일주' and v_b->>'title' = '80일간의 세계일주' then
        v_merged := jsonb_set(v_merged, '{title}', to_jsonb(v_b->>'title'), true);
      end if;
      -- 빠진 모임 링크만 더한다.
      v_mlinks := case when jsonb_typeof(v_merged->'links') = 'array' then v_merged->'links' else '[]'::jsonb end;
      for v_l in select value from jsonb_array_elements(v_new_links) loop
        if not exists (
          select 1 from jsonb_array_elements(v_mlinks) el
          where el->>'club' = v_l->>'club'
            and (coalesce(el->>'date', '') = coalesce(v_l->>'date', '') or coalesce(el->>'date', '') = '' or coalesce(v_l->>'date', '') = '')
        ) then
          v_mlinks := v_mlinks || jsonb_build_array(v_l);
        end if;
      end loop;
      v_merged := jsonb_set(v_merged, '{links}', v_mlinks, true);
      v_match_id := v_match->>'id';
      v_books := (
        select coalesce(jsonb_agg(case when e->>'id' = v_match_id then v_merged else e end order by ord), '[]'::jsonb)
        from jsonb_array_elements(v_books) with ordinality as t(e, ord)
      );
    else
      v_books := v_books || jsonb_build_array(v_b);
    end if;
  end loop;

  -- 목표 (기존 우선)
  v_goals := coalesce(case when jsonb_typeof(p_add->'goals') = 'object' then p_add->'goals' else '{}'::jsonb end, '{}'::jsonb) || v_goals;

  return jsonb_build_object(
    'demo', case when p_base ? 'demo' then p_base->'demo' else coalesce(p_add->'demo', 'false'::jsonb) end,
    'goals', v_goals,
    'clubs', v_clubs,
    'books', v_books
  );
end $$;

-- 10. 기기 기록 / 기본 일정 병합 RPC --------------------------------------------
create or replace function public.sg_state_merge(p_token text, p_data jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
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
  select * into v_row from public.sg_user_state where user_id = v_uid;
  v_base := coalesce(v_row.data, public.sg_seed_state());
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

create or replace function public.sg_state_merge_seed(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := public.sg_auth_user(p_token);
  v_row public.sg_user_state;
  v_base jsonb;
  v_seed jsonb := public.sg_seed_state();
  v_merged jsonb;
  v_upd timestamptz;
  v_bc int; v_bb int; v_ac int; v_ab int;
begin
  if v_uid is null then return jsonb_build_object('ok', false, 'code', 'unauthorized'); end if;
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

-- 11. 함수 실행 권한: service_role 만 -----------------------------------------
do $$
declare
  fn text;
begin
  foreach fn in array array[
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
