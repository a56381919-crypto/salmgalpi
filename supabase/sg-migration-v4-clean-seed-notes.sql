-- 삶,갈피 — v4: 2027 독서모임 시드의 책 note(감상 칸) 자동 문구 제거 ------------------------
-- 2026-12-31 제보: 모임 책을 '지금 읽고 있는 책'으로 등록하면 책 기록 모달의
--   "감상 또는 기억하고 싶은 문장"(book.note)에 모임 일정 안내 문구가 채워져 있었다.
-- 원인: v1 sg_seed_state() 시드의 49권 book.note 에 모임 일정·회차·조 안내 문구가 들어 있었고,
--   책 등록/수정 폼이 같은 note 필드를 감상 칸으로 보여 준다.
-- 해결: 시드의 book.note 를 빈 문자열로 둔다. 일정 정보는 이미 각 책 links(date·portion)에 있다.
--   기존 계정에 이미 저장된 자동 문구는 앱(index.html)이 열릴 때 안전하게 1회 정리한다.
-- 적용: Supabase SQL Editor 또는 Management API. 재실행 안전(idempotent).
--   ※ 이 파일은 v1 의 sg_seed_state() 정의(§5)를 그대로 대체한다. 다른 함수·테이블은 바꾸지 않는다.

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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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
      "note": "",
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

do $$
begin
  execute 'revoke all on function public.sg_seed_state() from public, anon, authenticated';
  execute 'grant execute on function public.sg_seed_state() to service_role';
end $$;

notify pgrst, 'reload schema';
