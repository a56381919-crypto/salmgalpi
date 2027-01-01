# 삶,갈피 — READING JOURNAL

올해 독서 목표와 책장, 독서모임 기록을 한곳에 모은 **삶,갈피** 웹앱입니다.
따뜻한 오트밀·크림 바탕에 딥 포레스트 그린 포인트, 책 표지 카드(✦ ✿ ◇ ❧ ✴ ❦)와
명조 계열 글꼴로 차분하게 읽히는 독서 저널입니다.

- 배포 주소: https://salmgalpi.vercel.app (Vercel `alicia-bca3` 팀)
- GitHub 저장소: https://github.com/a56381919-crypto/salmgalpi
- 저장: **Supabase 서버 자동 동기화 + 이 기기 `localStorage`(`reading-seasons-v1`) 캐시**. 아이폰·아이패드·PC 어디서 로그인해도 같은 책장이 열립니다.
- 처음 열면 **로그인 화면**이 뜨고, `회원가입`으로 나만의 아이디(한글·영문·숫자 2~20자)·비밀번호(4자 이상)를 만들면 **빈 책장(모임 0개 · 책 0권)**으로 시작합니다. 로그인 화면의 가입 안내는 “나만의 독서 기록장을 바로 시작할 수 있어요.”입니다.
- **2027 독서모임 4개 모임 · 49회 일정**(나무 다단계 12 + 한국사 연구모임 12 + Mama Bear Project 24 + 숲티처 모임 1)은 **`전미경` 계정 전용 개인 일정**입니다. 다른 계정은 가입·조회·병합 어느 경로로도 이 일정을 받지 못하고(`sg_state_merge_seed`가 `forbidden` 반환), 설정의 `2027 독서모임 일정 불러오기` 버튼도 `전미경` 로그인일 때만 보입니다.
- 이미 이 기기 `localStorage`에 예전 기록이 남아 있으면, 서버 기록을 덮어쓰기 전에 **기기 기록을 서버로 합칠지** 안내합니다. 같은 모임·책(ID·ISBN·제목+저자·같은 모임 같은 날짜 링크)은 중복으로 넣지 않고, 기존 기록(상태·페이지·메모·독서 기록)은 그대로 두며, 비어 있는 서지 정보(저자·출판사·ISBN·표지·쪽수)만 새 값으로 채웁니다.
- 예전 버전의 예시 책장 데이터가 브라우저에 남아 있으면 상단 안내의 `빈 책장 시작` 으로 비울 수 있습니다.

## 탭 구성

| 탭 | 내용 |
| --- | --- |
| **홈** | 통합 초록 개요 카드(나의 독서 생활 · 올해 목표/읽은 책/읽을 책/읽는 중) · 다가오는 독서모임(오늘~4주 뒤(D+28) 일정, 날짜순 · D-day 배지) · 지금 읽고 있는 책(완독 버튼 · 모임 책에서 선택 가능) · 읽기를 기다리는 책(다가오는 모임 날짜순 최대 6권) |
| **책장** | 상태별 필터(읽을 책 / 읽는 중 / 읽은 책) · 제목·저자 검색 · 표지형/목록형 전환 · 책 상세 열기 |
| **등록** | 새 책 등록 모달 — **도서 검색**(예스24 우선 · 실패/0건이면 Open Library 자동 폴백 · 통합/책 제목/작가/ISBN) 또는 직접 등록 (제목·저자·출판사·ISBN·표지 사진/이미지 주소·독서 상태·완독일·전체/읽은 페이지·별점·감상 메모·독서모임 연결) |
| **목표** | 연도 선택 · 연간 목표 링(달성률/남은 권수) · 목표 수정 · 월별 완독 막대그래프 · 전체/개인/모임 완독 통계 · 올해 읽은 책 |
| **모임** | 독서모임 카드 · 새 모임 추가/수정/삭제 · **초대 코드로 참여** · 모임 상세의 **모임 공유(초대 코드 켜기·복사·재발급·끄기)** 와 **함께 읽는 멤버 현황** · 모임 책장 · 모임 기록(날짜·분량·발제 질문·질문 제출/참석 확인·나눔 기록·독서 상태) |

## 주요 동작

- **도서 검색 등록**: 새 책 등록 모달에서 **예스24 오픈 API**로 국내·해외 도서를 먼저 검색하고(결과 0건이거나 검색 서비스에 연결할 수 없으면 기존 **Open Library** 검색으로 자동 폴백) 결과를 고르면 제목·저자·출판사·ISBN·쪽수·표지가 자동으로 채워집니다. 결과 카드 아래 출처는 `출처: YES24 · 판본과 표지를 확인해 주세요.`(폴백 시 `출처: Open Library · …`)로 표시합니다. 결과가 없으면 `직접 등록 · 표지 사진 추가` 로 이어서 입력합니다.
- **표지 사진**: `사진 선택` 으로 고른 이미지는 최대 360×540 JPEG로 줄여 브라우저 저장소에 저장하고, `이미지 주소로 등록` 으로 URL 표지도 쓸 수 있습니다. `표지 제거` 로 지울 수 있습니다.
- **책 상세 보기**(책 기록 모달): 출판사·ISBN, 쪽수·진행률 업데이트, 상태 변경(읽을 책 → 읽는 중 → 읽은 책), 완독일 기록, 별점, 감상/문장 메모, 표지 사진/주소, 독서모임 연결 수정, 삭제.
  - 읽은 페이지가 전체 페이지보다 많으면 저장하지 않고 안내합니다.
  - 같은 ISBN 이거나 같은 제목·저자의 책이 이미 있으면 중복 등록하지 않고, 새로 고른 독서모임만 기존 책에 연결합니다.
  - 상태를 `읽은 책` 으로 바꾸면 완독일(기본 오늘)이 기록되고, 전체 페이지가 있을 때 읽은 페이지가 전체 페이지로 맞춰집니다.
  - 저장 공간이 부족하면 저장하지 않고 표지를 줄이거나 백업 후 정리하라는 안내를 보여 줍니다.
- **완독 버튼**(홈 `지금 읽고 있는 책` 카드 · 책장 목록형): `reading` 카드 오른쪽 위의 `✓ 완독` 을 누르면 책 상세를 열지 않고(`event.stopPropagation()`) 바로 `status: 'done'`, `doneDate`(비어 있으면 오늘, 있으면 유지), 전체 페이지가 있으면 `page = pages` 로 바꾸고 `save()` 로 동기화한 뒤 홈을 다시 그립니다. 토스트 `『책 제목』 완독! 읽은 책으로 옮겼어요.`
- **모임 상세**: 모임별 책 목록을 날짜 순으로 보여 주고, `기록` 에서 모임 날짜·읽을 분량·발제 질문·제출/참석 여부·나눔 기록·독서 상태를 편집합니다.
- **설정(⚙)**: 내 계정·동기화 상태, 기록 백업 다운로드(`salmgalpi-backup-YYYY-MM-DD.json`, 서버에도 저장), 백업 파일 불러오기(형식 검증 후 교체·서버에도 저장), **2027 독서모임 일정 불러오기(4개 모임 · 49회)** (`전미경` 계정에서만 표시) — 빠진 일정만 기존 책을 건드리지 않고 병합, 책장 전체 비우기, 비밀번호 변경, 로그아웃, **회원 탈퇴**(맨 아래 연한 붉은 위험 영역 → 확인 모달에서 현재 비밀번호 확인 후 영구 탈퇴).

## 글씨체

원작 시안과 같은 웹폰트를 셀프 호스팅합니다(`fonts/`).

- 제목·브랜드: **Gowun Batang** (400 / 600–700) — Google Fonts, SIL Open Font License 1.1
- 본문 UI·표지·탭: **RIDIBatang** (리디바탕 400) — RIDI Corp., SIL Open Font License 1.1
- 기본 본문: 시스템 산세리프 (`-apple-system`, `Apple SD Gothic Neo`, `Malgun Gothic`)
- 오늘 날짜·숫자 강조 등 일부 : Georgia 계열 세리프

## 홈 화면에 추가

- **iPhone / iPad (Safari)**: 공유 버튼 → `홈 화면에 추가`
- **Android (Chrome)**: 메뉴 → `홈 화면에 추가`
- `apple-touch-icon`(180×180), `manifest.json`, `viewport-fit=cover`, 테마 색 `#f7f3e9`, 상단/하단 안전 영역(`env(safe-area-inset-*)`)을 반영했습니다.

## 계정·서버 동기화 (2026-12-27 · Supabase `sg_` 전용)

- 로그인 화면: `삶,갈피` 오트밀·딥그린 감성의 카드형 화면. `로그인`/`회원가입` 탭, 아이디는 소문자 정규화(`^[가-힣a-z0-9]{2,20}$`), 비밀번호 4자 이상. 로그인은 60일 세션 토큰(서버에는 SHA-256 해시만 저장)으로 유지됩니다.
- 비밀번호는 Postgres `pgcrypto` bcrypt 해시로만 저장합니다. `설정 → 비밀번호 변경`은 현재 비밀번호를 확인하고 다른 기기 세션은 로그아웃합니다.
- 기록 구조는 기존 `{demo, goals, clubs, books}` JSON을 그대로 `sg_user_state.data`(jsonb)에 저장합니다. 화면에서 저장(`save()`) 시 350ms 디바운스로 `POST /api/state`에 저장하고, 로그인·새로고침·탭 복귀(`visibilitychange`·`focus`) 시 `GET /api/state`로 최신 상태를 받아옵니다. 오프라인이면 이 기기에 계속 저장하고 연결되면 다시 보냅니다.
- `2027 독서모임 일정 불러오기` 버튼(`전미경` 계정 전용 — 다른 계정이 호출하면 `forbidden`): 서버에서 기본 일정을 현재 기록에 안전 병합합니다. 같은 모임(id 또는 이름+연도)·책(id·ISBN·제목+저자·같은 모임 같은 날짜 링크)은 중복으로 넣지 않고, 기존 책의 상태·페이지·메모·별점·독서 기록은 덮지 않으며 빈 서지 정보만 채웁니다. 예전 시드 제목 `80일의 세계일주`는 `80일간의 세계일주`로 바로잡습니다.

### API (Vercel Serverless · `api/`)

| 엔드포인트 | 동작 |
| --- | --- |
| `POST /api/auth` | `signup`(가입 + **빈 책장** `{demo:false,goals:{},clubs:[],books:[]}`) · `login` · `logout` · `me` · `changePassword` · `deleteAccount`(회원 탈퇴 — 로그인 토큰 + 현재 `password` 재검증 후 내 계정 삭제. 성공 `{ok:true}`, 토큰 없음/만료 `401 unauthorized`, 비밀번호 누락 `400 password_required`, 비밀번호 틀림 `403 wrong_password`) |
| `GET /api/state` | `Authorization: Bearer <token>` — 최신 기록 불러오기(상태 행이 없으면 빈 책장으로 생성) |
| `POST /api/state` | `{action:'save', token, data}` 저장 · `{action:'merge', token, data}` 기기 기록 안전 병합(상태 행이 없으면 빈 책장 기준) · `{action:'seed_merge', token}` 기본 일정 병합(**`전미경` 계정 전용**, 다른 계정은 `{ok:false,code:'forbidden'}`) |
| `GET /api/books` | 예스24 오픈 API 도서 검색 프록시 — `?q=<검색어>&mode=all\|title\|author\|isbn&limit=10`(limit 1~20, q 최대 100자). 서버가 `https://apis.yes24.com/v1/goods/itemList`(통합·제목·작가) / `itemDetail`(ISBN13, ISBN10은 ISBN13으로 변환)를 `X-Api-Key` 헤더로 호출해 `{ok:true, source:'YES24', results:[{title, author, publisher, isbn, pages, cover, year, source:'YES24', link}]}` 로 정규화(음반·DVD 등 비도서 상품과 빈 제목 제외). 결과 없음(`SEARCH_001`·`GOODS_001`·`GOODS_002` 404)은 `200 {ok:true, results:[]}`, 빈 검색어·길이 초과·잘못된 mode/limit/ISBN은 `400`, 키 없음 `503 missing_key`, 예스24 장애 `502/503/504`(upstream_auth·upstream_error·rate_limited·upstream_unavailable·upstream_timeout 등) |
| `GET/POST /api/share` | 모임 초대 코드 공유 — `list`(내가 방장인 공유 + 참여 중인 공유) · `preview`({code} 모임 미리보기, 꺼진/없는 코드는 `not_found`) · `enable`({clubId} 방장 공유 켜기·새 6자리 코드) · `refresh`({clubId} 코드 재발급, 이전 코드 무효) · `disable`({clubId} 공유 끄기) · `join`({code} 참여, 내 기록에 모임·도서 안전 병합) · `leave`({shareId} 나가기, 개인 기록 유지) · `pull`({shareId} 방장이 바꾼 최신 일정·도서 반영) |

- 환경변수(서버에만 존재, 클라이언트 비노출): `SUPABASE_URL`(`https://nwvnwhucpfjuplectnij.supabase.co`), `SUPABASE_SERVICE_ROLE_KEY` — Vercel `salmgalpi` 프로젝트의 production/preview/development에 등록.
- 도서 검색 환경변수(서버 전용): `YES24_API_KEY` — 예스24 오픈 API 키. Vercel `salmgalpi` 프로젝트의 **production·preview**에 등록(암호화). 선택: `YES24_API_BASE_URL`(기본 `https://apis.yes24.com`), `YES24_TIMEOUT_MS`(기본 8000ms, 최대 15000). 키는 `api/books.js` 안에서만 읽고 응답·로그·브라우저 코드에 담지 않습니다.
- Supabase 스키마: `supabase/sg-migration-v1.sql` · `supabase/sg-migration-v2-empty-signup.sql` · `supabase/sg-migration-v3-club-share.sql`(모두 여러 번 실행해도 안전). 기존 `studies`·`hy_*`·`mt_*` 객체는 건드리지 않습니다.
  - `sg_shared_clubs`(방장 `owner_user_id`, `club_id`, `invite_code` unique 6자리, `club_snapshot`, `is_active` 기본 false, `snapshot_updated_at`) · `sg_shared_club_members`(`shared_club_id`, `user_id`, `display_name`, `role` owner/member, `progress_snapshot`, `joined_at`) — RLS 활성화, `anon`/`authenticated` 권한 0, `service_role`만 접근.
  - v3 RPC(모두 `security definer`, `service_role` 전용): `sg_share_list` · `sg_share_preview` · `sg_share_enable` · `sg_share_refresh_code` · `sg_share_disable` · `sg_share_join` · `sg_share_pull` · `sg_share_leave` 와 내부 도우미(`sg_share_random_code`·`sg_share_normalize_code`·`sg_share_local_club_id`·`sg_share_snapshot_from_state`·`sg_share_progress_from_state`·`sg_share_sync_after_save`·`sg_share_merge_into_state`·`sg_share_members_json`·`sg_share_json`). `sg_state_save`·`sg_state_merge`·`sg_state_merge_seed`는 저장 직후 `sg_share_sync_after_save`로 방장 공유 스냅샷과 내 멤버십 진행 상태를 자동 갱신합니다.
  - `sg_users` · `sg_sessions` · `sg_user_state` — RLS 활성화, `anon`/`authenticated` 권한 0, `service_role`만 접근.
  - RPC(모두 `security definer`, `service_role` 전용): `sg_auth_signup` · `sg_auth_login` · `sg_auth_logout` · `sg_auth_me` · `sg_change_password` · `sg_state_get` · `sg_state_save` · `sg_state_merge` · `sg_state_merge_seed`(전미경 전용) · 내부 `sg_seed_state` · `sg_empty_state` · `sg_merge_state` · `sg_auth_user`.
- 기본 일정 원본: `supabase/sg-seed-2027.json` (4개 모임 · 49권 — 48회 도서 + `namu12 글쓰기 모임`). `sg_seed_state()`로 내장되어 있으며 `전미경` 계정 전용입니다.

### 2027 독서모임 기본 일정 · 표지

| 모임 | id | 일정 | 표지 |
| --- | --- | --- | --- |
| 나무 다단계 모임 (시즌9) | `clubnamu9` | 2027-01-05 ~ 06-22, 12회 (`namu01`~`namu12`, 12회차 `글쓰기 모임`은 도서 아님) | `covers/namu-01.jpg`~`namu-09.jpg` (9권) |
| 한국사 1년과정 상반기 연구모임 | `clubkorea2027` | 2026-12-29 ~ 2027-06-15, 12회차 (`kor01`~`kor12`) | `covers/kor-01.jpg`~`kor-10.jpg` (10종, 동일 도서 재사용) |
| Mama Bear Project (2027) | `clubmamabear2027` | 2027-01-22 ~ 12-31, 24회 (`mama01`~`mama24`, 9권) | `covers/mama-01.jpg`~`mama-09.jpg` (9권) |
| 숲티처 모임 | `clubsupteacher2027` | 2027-01-03, 1회 (`sup01` 습관이 영성이다) | `covers/sup-01.jpg` |

- 모임 상세 카드에는 표지·제목과 함께 **저자 · 출판사 · 쪽수**, 날짜·회차·분량(리더·그룹 포함) 이 표시됩니다.
- `safeCover()`는 `https://`·`data:image/jpeg;base64,...` 외에 같은 출처 상대경로 `covers/[a-z0-9-]+\.(jpg|jpeg|png|webp)`도 허용합니다(정적 파일이라 초고속 로딩·DB 용량 절약).

## 검증 기록 (2026-12-27)

- Supabase 마이그레이션 2회 실행 모두 성공(재실행 안전). 기존 테이블 무사: `studies` 3 · `hy_families` 1 · `hy_sessions` 2 · `hy_planner_state` 1 · `mt_members` 4 · `mt_messages` 190 · `mt_sessions` 12 (적용 전후 동일).
- 커밋: `96b0948`(서버 동기화·계정·시드·표지·서지) → `ea5b6a0`(모임 상세 서지 표시·병합 안내 조건) → `2d0dfd6`(상세 줄바꿈·버튼) → `origin/main` push, Vercel 자동 배포 READY 확인.
- 배포 정적 파일 39개(`index.html`·`manifest.json`·`icons/`·`fonts/`·`covers/`) SHA-256 전부 로컬 저장소와 일치(불일치 0·누락 0).
- Playwright 검증(배포 미러 + 실제 배포 Vercel 함수 + 실제 Supabase): **126/126 통과**, 콘솔·페이지 오류 0, 4xx/5xx 0.
  - 빈 기기 회원가입 → 4개 모임 · 49권 자동 시드 → 홈 `다가오는 독서모임` 4개(12.29 → 01.03 → 01.05 → 01.12, 날짜순) → 모임 4개 → 나무 다단계 12회(표지 11장 로드, 저자·출판사·쪽수) → 한국사 12회(표지 12장, 4·8회차 전미경 리더, 7·9회차 B그룹, 10회차 C그룹) → Mama Bear 24회(표지 9종 24장) → 숲티처 1회(표지 1장).
  - 책 추가/수정 → 서버 반영 → 새로고침 유지, 설정 동기화 상태, 시드 1권 삭제 후 `일정 불러오기`로 복구(중복 0), JSON 내보내기, 로그아웃/재로그인, 비밀번호 변경·새 비번 로그인, 가로 넘침 0(390/1280).
  - **기기 `localStorage`에 기존 24회 일정이 이미 있는 상태에서 신규 회원가입** → 병합 안내(`모임 2개 · 책 24권`) → `기기 기록 합치기` → **4개 모임 · 49권, id 중복 0, 모임+날짜 링크 중복 0**.
  - 예전 2개 모임·24권·빈 서지 상태 → `일정 불러오기(4개 모임 · 49회)` → 2개 모임·25권 추가로 49권, 빈 저자·출판사·쪽수·ISBN·표지 채움, `80일간의 세계일주` 제목 교정.
- 스크린샷(`screenshots/`, 저장소에는 미포함): `login.png`, `home.png`, `clubs.png`, `club-namu9.png`, `club-korea2027.png`, `club-mamabear2027.png`, `club-supteacher2027.png`, `merge-prompt.png`, `settings.png`, `home-desktop.png`.
- 검증 스크립트/리포트: `work/salmgalpi/verify_live.py`, `work/salmgalpi/mirror_server.py`, `work/salmgalpi/verify-live-report.json`, `work/salmgalpi/deploy-sha.json`. 테스트 계정 3개와 데이터는 모두 삭제(종료 시 `sg_users`·`sg_sessions`·`sg_user_state` 0행).

## 검증 기록 (2026-12-27 · 신규가입 빈 책장 전환 · v2)

- 커밋 `beb0c5f` → `main` push, GitHub Vercel 상태 `success`(“Deployment has completed”), 배포 `index.html` SHA-256이 로컬과 일치.
- 마이그레이션 `supabase/sg-migration-v2-empty-signup.sql` 2회 연속 실행 성공(재실행 안전).
  - `sg_empty_state()` 추가 · `sg_auth_signup`/`sg_state_get`/`sg_state_merge`(상태 행 없을 때)는 빈 책장 사용 · `sg_state_merge_seed`는 `전미경`이 아니면 `forbidden`.
  - `sg_empty_state` 포함 모든 `sg_*` 함수: `anon`/`authenticated` 실행 불가, `service_role`만 가능.
- 실제 배포 API 검증 **21/21 통과**(`work/salmgalpi/verify-v2-api-report.json`) — 임시 계정 가입 `seeded:false`, 상태 `{demo:false,goals:{},clubs:[],books:[]}`(모임 0 · 책 0), `seed_merge` → `{ok:false,code:'forbidden'}`(데이터 미포함), 기기 기록 `merge` → 자기 1모임·1책만 반영(시드 4모임·49책 미유입), 상태 행 삭제 후 `GET` → 빈 책장 재생성, 상태 행 삭제 후 `merge` → 빈 책장 기준, `전미경` 계정 `sg_state_merge_seed` 허용(트랜잭션 안에서만 확인 후 롤백, `added 0/0`, 모임 4개·책 49권).
- 실제 배포 UI(Chrome, 1280): 로그인 화면에 2027 일정 문구 없음(“나만의 독서 기록장을 바로 시작할 수 있어요.”) · 회원가입 탭 “나만의 아이디와 비밀번호를 만들면 빈 책장이 열려요.” · 임시 계정 가입 → 홈 0 / 30권 · 0권, 모임 0개, 설정에 `2027 독서모임 일정 불러오기` 버튼 없음 · `username === '전미경'` 조건에서 버튼 표시 확인 · 로그아웃 → 로그인 화면 복귀.
- `전미경` 계정(`c9a0c1e0-6b69-4071-9bc6-4219c7cc6900`) `sg_user_state` 변경 전후 md5 `d8e2014339f585c8de80da214c627261` 동일, `updated_at 2026-12-27 04:51:11 UTC` 그대로, **모임 4개 · 책 49권**.
- 다른 서비스 테이블 무손상(전후 동일): `studies` 3 · `hy_families` 1 · `hy_sessions` 2 · `hy_planner_state` 1 · `mt_members` 4 · `mt_messages` 190 · `mt_sessions` 12.
- 임시 테스트 계정 2개(`sgtemptyapi1227`, `sgtemptyui1227`)와 연결 `sg_sessions`·`sg_user_state` 삭제 → `sg_users` 1 · `sg_sessions` 1 · `sg_user_state` 1(`전미경`만).
- 임시 Supabase PAT(`salmgalpi-emptysignup-temp-1227`) 대시보드에서 삭제 · vault `SUPABASE_PAT` 삭제(0개) · 브라우저 닫음.
- 산출물: `work/salmgalpi/sg-state-before-v2-2026-12-27.json`, `sg-state-after-v2-2026-12-27.json`, `verify-v2-api-report.json`, `v2-shots/`.

### 홈 개선 (2026-12-28)

- **다가오는 독서모임**: 개수 제한 없이 `today()` 이상 ~ **오늘 + 28일(D-28)** (`upcomingRangeEnd()`, 예: 2027-01-01 → 2027-01-29, 2026-12-28 → 2027-01-25)까지의 모든 독서모임 일정을 날짜순으로 표시합니다. 오늘부터 4주 뒤 같은 요일까지 포함하고 D-29부터는 보이지 않습니다. (2027-01-01 기준 1/3 ~ 1/26 6건, 2/2 별(1/2) 이상 제외. 2026-12-28의 기존 "다음 달 말일까지" 규칙은 2027-01-01 사용자 요청으로 이 4주 필터로 바뀌었습니다.)
- **모임 날짜 D-day**: `ddayText()`/`ddayBadge()` — 로컬 달력 날짜 기준 자정 차이(UTC 밀림 없음)로 `D-Day` · `D-n` · `D+n`. 홈 `다가오는 독서모임` 각 행, `모임 책 선택` 모달의 각 책, `모임` 상세(오늘 이후 일정만)에 작은 배지로 표시합니다(D-3 이내 진한 그린, D-7 이내 연한 강조, 당일 테라코타).
- **읽기를 기다리는 책**: 저장 순서 대신 각 책의 **가장 이른 다가오는 모임 날짜** 오름차순으로 정렬한 뒤 최대 6권(`.slice(0,6)`). 다가오는 모임이 없는 책(모임 없음·지난 일정·없는 모임 링크·날짜 없음)은 뒤로 보내고 같은 날짜·모임 없음은 저장 순서를 유지합니다.
- **모임 책 선택**: 홈 `지금 읽고 있는 책`이 비면 빈 카드에 `책 등록` 과 함께 `모임 책에서 선택`, 이미 있으면 섹션 아래 `＋ 모임 책 선택` 버튼.
  - 모달 `모임 책 선택`: 모임에 연결된 책 중 `reading`이 아닌 책을 다가오는 모임 날짜순(지난 모임 책은 뒤로)으로. 상단 `전체` + 모임별 필터 칩, 제목·저자 검색, 표지·제목·저자·모임 이름·모임 날짜·D-day 표시.
  - `namu12` 글쓰기 모임처럼 서지 정보가 없는 항목(저자·ISBN·표지·쪽수 모두 없음)과 이미 `reading`인 책은 목록에서 빼고 개수를 안내합니다.
  - 책을 누르면 즉시 `status: 'reading'`, `startDate`가 비어 있으면 오늘 날짜로 채우고 기존 `save()` 동기화를 탑니다. 모달을 닫고 홈을 다시 그리며 토스트를 보여 줍니다.
  - 모임에 연결된 책이 하나도 없으면 `등록된 모임 책이 없어요.` 와 `모임 보기` · `책 등록` 버튼을 안내합니다.

### 홈 개선 3 (2026-12-28)

- **섹션 순서**: 홈은 `다가오는 독서모임` → `지금 읽고 있는 책` → `읽기를 기다리는 책` 순서입니다.
- **완독 버튼**: `readingCard` 를 `div.reading-card[role=button]` 로 바꿔 카드 안에 작은 `✓ 완독` 버튼(`.done-btn`)을 둡니다. 버튼은 `event.stopPropagation()` 으로 상세 모달을 열지 않고 `completeReading(id)` 만 실행합니다(카드 본문 클릭·키보드 Enter 는 기존대로 책 기록 모달). `save()` 가 실패하면 상태·완독일·페이지를 되돌립니다.
- **다 읽은 책 숨김 규칙 (`isFinishedAndExpired(book)`)**: `status === 'done'` 인 책만 대상으로 한 곳에서 관리합니다.
  - 모임 책(`links` 에 `data.clubs` 에 있는 모임이 연결): 다가오는 모임 일정(`l.date >= today()`)이 하나도 없으면(모임이 끝나면) 숨김.
  - 모임 없는 개인 책: `doneDate`(없으면 `endDate`, 그것도 없으면 오늘로 간주) 기준 7일 이상 지났으면(`today - doneDate >= 7`) 숨김.
  - 적용: 홈 `다가오는 독서모임` 목록과 `모임 책 선택` 목록. (`읽기를 기다리는 책` 은 `todo`, `지금 읽고 있는 책` 은 `reading` 만 보여 이미 자동으로 빠지며, `reading` 책은 `startDate` 가 오래돼도 계속 표시합니다.)
  - **책장·목표의 영구 기록은 삭제하지 않습니다**: `책장 → 읽은 책`(상태 필터)과 `모임` 탭·모임 상세의 지난 모임 기록은 그대로 남습니다.
  - `모임 책 선택` 에서 모임이 아직 남은 `done` 책은 재독용으로 남기고 날짜 옆에 `완독` 배지(`.done-tag`)를 표시합니다. 제외된 모임 완독 책은 하단 안내에 `모임이 끝난 완독 책 N권` 으로 표시합니다.

## 검증 기록 (2026-12-28)

- 커밋 `b14ad4a`(다가오는 독서모임 다음 달 말일까지) → `ffdf9ac`(읽기를 기다리는 책 정렬 · 모임 책 선택 · D-day) → `main` push. GitHub Vercel 상태 `success`("Deployment has completed"), 배포 `index.html` SHA-256 `8cb8140ac46cf63684a8f72d5236d0d2c8616b9250783fd28a36c9104cf14838` 이 로컬과 일치, 미러 정적 파일 39개 불일치 0 · 누락 0.
- Playwright(배포 미러, `/api/state` 는 전미경 계정 스냅샷을 라우트로 응답 — 실제 DB 무접촉, 콘솔·페이지 오류 0): **20/20 + 57/57 통과**.
  - 2026-12-28 기준 `다가오는 독서모임` 7건: 12.29 어린이를 위한 역사의 쓸모 1(D-1) → 01.03 습관이 영성이다(D-6) → 01.05 사랑의 학교 1(D-8) → 01.12 고래 233마리(D-15) → 01.19 옹주의 결혼식(D-22) → 01.22 죄를 말하다 1/3 · Mama Bear Project(D-25) → 01.26 한국사 편지 1(D-29). 2/2·2/5·2/16·2/19·2/23 등 2월 일정 제외. (12/29 한국사 1회차는 `today()` 이상이라 함께 표시)
  - 경계: 2027-01-01 → 2027-02-28(11건, 3/2 제외) · 2027-12-15 → 2028-01-31 · 2028-01-10 → 2028-02-29 · 2026-12-30 → 1월 6건 · 빈 책장 안내.
  - `읽기를 기다리는 책` 2026-12-28: 어린이를 위한 역사의 쓸모 1(12/29) → 습관이 영성이다(1/3) → 사랑의 학교 1(1/5) → 고래 233마리(1/12) → 옹주의 결혼식(1/19) → 죄를 말하다 1/3(1/22), 6권. 2027-01-01: 습관이 영성이다 → 사랑의 학교 1 → 고래 → 옹주 → 죄를 말하다 → 한국사 편지 1. 합성 데이터로 같은 날짜 저장 순서 유지 · 모임 없음/지난 일정/없는 모임/날짜 없음은 뒤로 확인.
  - `모임 책 선택`: 빈 카드 버튼 2개 · 모달 칩 5개(전체+4모임) · 후보 48권(49−글쓰기 모임) · 칩(한국사 12 · Mama Bear 24) · 검색 · 선택 시 `status:'reading'` + `startDate` + `POST /api/state save` + 홈 즉시 표시 · reading 1권/2권 상태에서도 추가 선택(47·46권) · 빈 계정 안내.
  - D-day 단위: 2026-12-28 기준 1/3 `D-6`, 1/5 `D-8`, 1/22 `D-25`, 2026-12-28 `D-Day`, 2027-01-01 `D-Day` · 1/3 `D-2`, 윤년 2028-02-28 → 2/29 `D-1` · 3/1 `D-2`.
- 스크린샷(390px, `browser/`): `salmgalpi-home-upcoming-2026-12-28-390.png`, `salmgalpi-picker-modal-2026-12-28-390.png`, `salmgalpi-picker-modal-dialog-2026-12-28-390.png`. 검증 스크립트 `work/salmgalpi/verify_upcoming.py` · `verify_picker.py`.

## 검증 기록 (2026-12-28 · 홈 섹션 순서 · 완독 버튼 · 완독 책 숨김)

- 커밋 `36dc210` (홈 지금 읽는 책을 읽기 대기 위로·완독 버튼 추가, 끝난 모임의 완독 책과 7일 지난 개인 완독 책 숨김) → `main` push. GitHub Vercel 상태 `success`("Deployment has completed"), 배포 `index.html` SHA-256 `7f637802b3de8b52d856f27853c8a5c9343b2e0b7ba50a45b75575ad1a49ebdf` 이 로컬과 일치, 미러 정적 파일 39개 불일치 0 · 누락 0.
- Playwright(`work/salmgalpi/verify_home_reading.py`, 로컬·배포 미러 모두, `/api/state`·`/api/auth` mock — 실제 DB 무접촉, 390px, 콘솔·페이지 오류 0): **36/36 통과**. 회귀 검증 `verify_upcoming.py` 20/20 · `verify_picker.py` 57/57 도 로컬·미러 모두 통과.
  - 섹션 순서: 홈 `다가오는 독서모임` → `지금 읽고 있는 책` → `읽기를 기다리는 책`, `지금 읽고 있는 책` 섹션 y좌표가 `읽기를 기다리는 책`보다 위(DOM 순서도 앞).
  - 완독 버튼: `reading` 카드 2개 모두 `완독` 버튼 표시(390px 카드 안·제목·진행률과 겹침 없음, 긴 제목 합성 데이터 포함), 버튼 클릭 → 상세 모달 안 열림 · `status:'done'` · `doneDate: '2026-12-28'` · `page=pages`(208) · `POST /api/state save` · 토스트 `『사랑의 학교 1』 완독! 읽은 책으로 옮겼어요.` · 홈에서 즉시 빠짐 · `책장 → 읽은 책`에 표시. 기존 `doneDate`(`2026-12-10`)가 있으면 유지, 쪽수 없는 책은 `page` 그대로. 카드 본문 클릭·키보드 Enter → 기존 `책 기록` 모달.
  - 완독 책 숨김 단위(`isFinishedAndExpired`): 모임 없는 `done` 3일 전 `false` · 6일 전 `false` · 7일 전 `true` · 8일 전 `true` · `doneDate` 없음 `false` · 모임 끝난 `done`(과거 일정) `true` · 날짜 없는 모임 링크 `done` `true` · 모임 남은 `done` `false` · 과거+미래 링크 `done` `false` · `reading`(시작 10일 전 포함) `false` · `todo` `false`.
  - 홈: 모임 없는 `reading`(`startDate` 10일 전)은 `지금 읽고 있는 책`에 그대로, 모임이 끝난 완독 책(`cl1`)은 `다가오는 독서모임`에서 빠지고, 모임이 남은 완독 책(`cl2 1/22` · `cl4 1/3`)은 다가오는 모임에 그대로. 완독 책은 `읽기를 기다리는 책`(todo)에 없음.
  - `모임 책 선택`: 모임 끝난 완독(cl1)·날짜 없는 완독(cl3) 제외, 모임 남은 완독(cl2·cl4)은 날짜 옆 `완독` 배지와 함께 표시, 안내 `모임이 끝난 완독 책 2권`. 완독한 `namu01`(모임 1/5 남음)도 즉시 `완독` 배지로 표시.
  - 영구 기록: `책장 → 읽은 책`에 개인 완독(3·6·7·8일 전·날짜 없음)·모임 완독(cl1~cl4) 모두 보존, 모임 상세(한국사)에 지난 모임 완독(`cl1`) 기록 그대로.
  - 전미경 스냅샷(모두 `todo`)에서도 섹션 순서 유지 · 빈 `reading` 안내(`책 등록` · `모임 책에서 선택`) · `읽기를 기다리는 책` 6권 그대로 · 빈 `reading` 상태 `reading-card` 0개 유지.
- 스크린샷(390px, `/workspace/browser/`): `salmgalpi-home-done-2026-12-28-390.png`(지금 읽고 있는 책의 `완독` 버튼과 아래 `읽기를 기다리는 책`), `salmgalpi-home-done-2026-12-28-390-full.png`.

## 검증 기록 (2026-12-29 · 완독 확인창 · 되돌리기 · 홈 최근 읽은 책)

- 커밋 `4cdd03b`(완독 확인창·토스트 되돌리기 추가, 홈 최근 읽은 책 3권 섹션 추가) → `main` push. GitHub Vercel 상태 `success`("Deployment has completed"), 배포 `index.html` SHA-256 `80065c4cf6c7ebdfb7bbf8313edfb7cbb4a26b677f483155fd6315b192e11fcf`(93,017 bytes) 이 로컬과 일치.
- Playwright(`work/salmgalpi/verify_undo.py` 40/40 · `verify_recent.py` 17/17 · `verify_home_reading.py` 36/36 · `verify_upcoming.py` 20/20 · `verify_picker.py` 57/57, 로컬·배포 미러 모두, `/api/state`·`/api/auth` mock — 실제 DB 무접촉, 390px, 콘솔·페이지 오류 0).
  - 완독 확인창: `✓ 완독` 클릭 → `confirm('『책 제목』을(를) 완독 처리할까요?\n완독하면 읽은 책으로 옮겨져요.')` 1회. 취소 시 상태·localStorage 무변경, `save()`(POST) 없음, 상세 모달 안 열림, 토스트 없음. 확인 시 `status:'done'` · `doneDate`(기존 값 있으면 유지, 없으면 오늘) · `page=pages` · save.
  - 되돌리기 토스트: `toast(msg,{actionLabel,onAction,duration})` 확장(기존 `toast(msg)` 1인자 그대로 2400ms). 완독 토스트에 `되돌리기` 버튼(6초 유지), 390px에서 문구·버튼 겹침·잘림·가로 넘침 없음, `pointer-events:auto`, 긴 제목 2줄에서도 배치 유지. 클릭 시 `status:'reading'` · 이전 `page`(예: 50, 40, 1199) · 이전 `doneDate`(값 또는 삭제) 정확 복원 · save · 홈 `지금 읽고 있는 책` 즉시 복귀 · `『책 제목』을(를) 읽는 중으로 되돌렸어요.` 토스트. 되돌리기 save 실패 시 `done` 상태로 재복구하고 안내 토스트.
  - 토스트가 사라진 뒤 기존 경로 유지: `책장 → 읽은 책` → 책 클릭 → 독서 상태 `읽는 중` 저장으로 복구 확인.
  - 홈 `최근 읽은 책`: `다가오는 독서모임` → `지금 읽고 있는 책` → `읽기를 기다리는 책` → `최근 읽은 책` 순. `done` 책을 `doneDate`(없으면 `endDate`, 둘 다 없으면 맨 뒤) 내림차순·같은 날짜는 배열 순서로 정렬해 최대 3권(3열 1줄, 390px). `isFinishedAndExpired` 숨김 대상(모임 끝난 완독·7일 지난 개인 완독)도 그대로 표시. 카드 클릭 → `책 기록` 상세 모달, `전체 보기` → `책장 → 읽은 책` 탭. 완독 책이 0권이면 섹션 숨김.
  - 전체 흐름: `지금 읽고 있는 책`에서 `✓ 완독` → 확인 → `최근 읽은 책` 맨 앞 등장(3권 유지) → 토스트 `되돌리기` → `지금 읽고 있는 책` 맨 앞 복귀·`최근 읽은 책` 원래 3권으로 원복.
- 스크린샷(390px, `/workspace/browser/`): `salmgalpi-undo-toast-2026-12-29-390.png`(완독 직후 `되돌리기` 버튼 토스트), `salmgalpi-undo-toast-long-2026-12-29-390.png`(긴 제목), `salmgalpi-home-recent-2026-12-29-390.png`(읽기를 기다리는 책 + 최근 읽은 책 3권), 같은 이름의 `-full.png`.

## 모임 초대 코드 공유 (2026-12-31)

- **기본값은 공유 꺼짐(OFF)**. 방장이 모임 상세에서 `모임 공유 켜기 · 초대 코드 만들기`를 누를 때만 6자리 코드가 생깁니다. 코드는 헷갈리는 `0/O/1/I`를 뺀 영문 대문자+숫자(32글자 × 6 = 32억 조합)이고, 코드로만 찾을 수 있습니다(모임 전체 검색 없음).
- **초대 코드로 참여**: `모임 → ＋ 모임`(모임 추가) 모달의 첫 영역 `초대 코드로 참여` — 입력란은 소문자·공백·기호를 대문자 6자리로 자동 정리하고, `찾기`를 누르면 모임 미리보기 카드(모임명, 연도, 도서 수, 함께 읽는 멤버 수, 다가오는 일정 3회 + D-day 배지)를 보여 줍니다. `참여하기`를 누르면 내 `sg_user_state`에 모임(로컬 id `sh`+12자리, `share{id, role:'member', clubId, snapAt}`)과 그 모임 도서가 **중복 없이 안전하게 병합**됩니다(같은 책 id가 있으면 개인 상태·쪽·별점·메모·감상·질문·나눔은 그대로 두고 빈 서지 정보와 이 모임 링크의 날짜·분량만 맞춤). 없는 코드·꺼진 코드는 같은 `not_found`로 안내합니다.
- **모임 상세(방장)**: `모임 공유` 카드 — `공유 중` 배지·참여 인원, 초대 코드 크게 보기(`3 U 5 K L H`), `복사`, `코드 재발급`(기존 코드 즉시 무효), `공유 끄기`. 끄면 코드 조회·참여·pull이 모두 차단(멤버 기록은 보존, 다시 켜면 새 코드 발급).
- **함께 읽는 멤버 현황**(방장·참여자 모두): 멤버별(방장 먼저, 나 표시) `완독 x/N · 읽는 중 y` 요약·진행 바와 도서별 상태 배지(읽을 책/읽는 중/완독)·쪽/%만 표시합니다. 개인 메모·감상·발제 질문·나눔 기록·다른 책장은 **절대 담기지 않습니다**(`club_snapshot`은 이름·연도·서지·일정만, `progress_snapshot`은 상태·쪽·%·갱신 시각만).
- **진행 상태 동기화**: 방장·참여자가 책 상태/쪽을 저장하면(`POST /api/state save`) 서버의 `sg_state_save`가 `sg_share_sync_after_save`를 호출해 `progress_snapshot`을 자동 갱신합니다. 상세 화면 새로고침(`새로고침`)이나 화면 복귀·저장 후에 서로의 현황이 반영됩니다.
- **방장 일정·도서 변경**: 방장이 모임 이름·연도·책·일정(날짜·분량)을 고치면 저장 시 `club_snapshot`이 갱신되고 `snapshot_updated_at`이 오릅니다. 참여자 상세에 `방장이 일정·도서를 업데이트했어요` 배너와 `최신 일정 반영` 버튼이 뜨며, 누르면 새 일정·도서만 병합(내 상태·쪽·메모·나눔 기록 유지)합니다.
- **모임 나가기**(참여자): 공유 멤버십만 해제합니다. 지금까지의 책과 독서 기록은 내 책장에 개인 모임으로 그대로 남습니다. 방장이 모임을 삭제하면 공유·멤버십도 자동 정리됩니다.

## 검증 기록 (2026-12-31 · 모임 초대 코드 공유)

- 커밋 `b1d8c29`(초대 코드 공유·참여 기능) → `bac502f`(모임 목록 공유 인원 즉시 갱신) → `a7e5c86`(모임 탭 진입 시 공유 정보 새로 불러오기) → `9cdf48a`(미리보기 줄바꿈) → `main` push, Vercel 자동 배포 READY, 배포 `index.html` SHA-256 `7a9268c17d185c95e959876792a4ae67e907b15af5892e0c626e87ffaeafa635`(115,655 bytes)이 로컬과 일치, 배포 미러 정적 파일 39개 불일치 0·누락 0.
- 마이그레이션 `supabase/sg-migration-v3-club-share.sql`을 실제 Supabase `nwvnwhucpfjuplectnij`에 2회 연속 적용 성공(재실행 안전). `sg_shared_clubs`·`sg_shared_club_members` RLS 활성화 + `service_role` 전용 정책 1개씩, 신규 `sg_share_*` 함수 17개 모두 `anon`/`authenticated` 실행 불가 · `service_role` 가능.
- 실제 배포 API + 실제 Supabase 검증 **72/72 통과**(`work/salmgalpi/verify_share_api_live.py`, `verify-share-api-live-report.json`): A 코드 발급(6자리, `0/O/1/I` 없음) · 스냅샷 필드가 `id/title/author/publisher/isbn/cover/pages/date/portion`뿐이고 다른 모임 책 `bk3`·메모·질문·나눔·별점·상태 없음 · 잘못된 코드 `not_found` · 짧은/애매한 코드 `bad_code` · 토큰 없음 `unauthorized` · 소문자·공백 코드 미리보기 정상 · 미리보기에 방장 아이디·비밀 없음 · 참여 시 `mybook+bk1+bk2`만 병합(비밀 책 없음) · B 개인 책 그대로 · bk1 개인 메모/질문 빈 값 · 멤버 목록 `방장+나`(초대 코드는 참여자에게 미노출) · B 진행(읽는 중 52/208 25%)이 A에게 보이고 진행 스냅샷 키는 `status/page/pages/pct/updated_at`뿐 · B 메모·나눔은 A에게 미노출 · A 진행(완독 100%·40%)과 일정 변경(2027-01-08)이 B에게 보이고 `snapshot_updated_at` 증가 · B pull 후 날짜만 반영·개인 상태/쪽/메모/나눔 유지·중복 0 · 재참여 멱등(idempotent) · DB `club_snapshot`·`progress_snapshot`에 개인 필드 0건 · 재발급 후 이전 코드 `not_found`·새 코드 정상 · 공유 끄기 후 미리보기·참여·pull 모두 차단 · 방장은 pull 불가(`forbidden`)·나가기 불가(`owner_use_disable`) · 나가기 후 멤버 1명·내 책 유지 · 방장 모임 삭제 시 공유 자동 삭제.
- 실제 배포 UI 검증(배포 미러 + 실제 배포 API, 390px, Playwright) **55/55 통과**(`work/salmgalpi/verify_share_e2e.py`, `share-ui-live-report.json`, 콘솔·페이지 오류 0): 모임 추가 모달 `초대 코드로 참여` · 소문자 입력 대문자 변환·공백 제거·6자리 제한 · 잘못된/짧은 코드 친절한 오류 · 미리보기 카드(모임명·도서 2권·멤버 1명·다가오는 일정·D-day) · 미리보기·B 화면·B 상태 JSON·B 저장 기록 어디에도 A의 비밀 메모·책·다른 모임 없음 · 참여 후 상세 이동·멤버 현황(방장/나)·모임 나가기 버튼 · B가 책 상세에서 읽는 중 52쪽·개인 감상 저장 → 멤버 현황 `52/208쪽 · 25%` · A 새로고침 후 모임 카드 `함께 2명`·B 진행 확인·B 메모 미노출 · A 일정 변경·완독 처리 → B 업데이트 배너·`최신 일정 반영` 후 날짜 반영·B 개인 기록 유지 · A 코드 재발급(이전 코드 차단) · A 공유 끄기 → B `공유를 꺼 두었어요` 안내·멤버 현황 숨김 · B 나가기 후 모임·책 유지·멤버십 해제 · A 다시 켜기 → 새 코드 → B 재참여 중복 0.
- 데이터 무손상: `전미경` 계정(`c9a0c1e0-6b69-4071-9bc6-4219c7cc6900`) `sg_user_state` md5 `df5152858edfa841e3e99d1c70396032`·모임 4개·책 49권·`updated_at 2026-12-30 04:58:54 UTC` 적용 전후 동일. 다른 테이블 동일: `studies` 3 · `hy_families` 1 · `hy_sessions` 4 · `hy_planner_state` 1 · `mt_members` 4 · `mt_messages` 198 · `mt_sessions` 13.
- 테스트 계정·공유 데이터 모두 정리: 종료 시 `sg_users` 1(`전미경`) · `sg_sessions` 1 · `sg_user_state` 1 · `sg_shared_clubs` 0 · `sg_shared_club_members` 0. 임시 Supabase PAT(vault `SUPABASE_PAT`) 삭제 완료(남은 named secrets 0개).
- 스크린샷(390px, `/workspace/browser/`): `salmgalpi-share-2026-12-31-owner-share-off.png` · `-owner-share-on.png` · `-owner-members.png` · `-owner-refreshed-code.png` · `-join-modal-empty.png` · `-join-modal-error.png` · `-join-preview.png` · `-member-joined.png` · `-member-progress-b.png` · `-member-update-banner.png` · `-member-share-off.png`.

## 날짜 입력칸 아이폰 삐져나옴 수정 (2026-12-31)

- 제보: "삶갈피 -> 모임날짜 네모상자가 밖으로 삐져나오는 문제가 있어 수정해줘 / 아이폰".
- 앱 전체에서 `input[type="date"]`가 있는 곳은 두 곳뿐입니다 — 모임 상세 → 책 `기록` 모달의 **모임 날짜**(`#date`, `field('모임 날짜','date',…,'date')`)와 책 등록·책 기록 모달의 **완독일**(`#doneDate`, 독서 상태가 `완독`일 때). 모임 추가·수정 모달에는 날짜 입력칸이 없습니다.
- 원인: iOS Safari는 날짜 입력칸을 네이티브 메뉴리스트 버튼 모양으로 그리면서, `appearance`가 살아 있으면 ① 기기 언어에서 가장 긴 날짜 문자열만큼의 `min-width`를 강제하고(예: `2027년 12월 31일`) ② `box-sizing: content-box`를 강제합니다(WebKit `RenderThemeIOS`). 그래서 `width:100%`(border-box)여도 padding 12px·border 1px가 폭에 더해져 폼 카드(네모상자) 오른쪽 밖으로 26px(카드 테두리 기준 9px) 넘쳐 보였습니다.
- 수정(`index.html` `<style>`만, JS·HTML·API·시드·공유 코드 무변경):
  - 공통 `input,select,textarea`에 `max-width:100%; min-width:0` 추가.
  - `input[type="date"]`(및 `time`·`datetime-local`·`month`·`week`)에 `-webkit-appearance:none; appearance:none; display:block; box-sizing:border-box; width:100%; max-width:100%; min-width:0; overflow:hidden; text-align:left`. `appearance:none`이 iOS의 최소 너비·content-box·최소 높이 보정을 끄고, 탭하면 날짜 피커는 그대로 열립니다(피커는 `type`에서 오지 그리기에서 오지 않음).
  - `::-webkit-date-and-time-value{margin:0; text-align:left; min-height:1.2em; min-height:1lh}` — iOS가 가운데 정렬하는 값을 왼쪽으로 맞추고, 빈 값일 때 한 줄 높이를 확보.
  - `::-webkit-datetime-edit*{padding:0}`, `::-webkit-calendar-picker-indicator{padding:0;margin:0}` — 데스크톱 엔진의 안쪽 여백 1~2px 제거.
  - `.dialog{min-width:0; max-width:100%}`, `.dialog .form-card{min-width:0; max-width:100%}` — flex 자식이 내용 최소 폭 아래로 줄어들 수 있게.

## 검증 기록 (2026-12-31 · 날짜 입력칸 아이폰 삐져나옴)

- 로컬 목 서버 + Playwright **Chromium 159.0.8154.6**, 360/375/390/430px **224/224 통과**(`work/salmgalpi/verify_date_overflow.py`, `date-overflow-report.json`): 홈 · 모임 목록 · 모임 상세 · 모임 추가(초대 코드) · 모임 수정 · 모임 기록(모임 날짜, 값 있음/빈 값) · 새 책 등록(완독일) · 책 기록 수정(완독일) 모달. 콘솔·페이지 오류 0.
  - 날짜 입력칸 실측(폭×높이 · 오른쪽 끝 = 폼 카드 내용 오른쪽 끝): 360px `254×44`·307=307 · 375px `269×44`·322=322 · 390px `284×44`·337=337 · 430px `324×44`·377=377 — **넘침 0**(form-card 내용 끝 기준, dialog 내용 끝 기준 모두), 같은 모달의 일반 입력칸(`#portion`/`#title`)과 폭·높이 일치(±0.6px).
  - 모달 넘침: `.dialog` `scrollWidth-clientWidth` 0, 모달 안 보이는 요소 중 내용 영역 밖으로 나간 것 0, `documentElement.scrollWidth-innerWidth` 0 (모든 모달·모든 폭).
  - computed style: `appearance none / -webkit-appearance none / box-sizing border-box / min-width 0px / max-width 100% / display block`.
  - 값 저장 무손상: 모임 날짜 `2027-01-05` → `2027-02-03` 저장 → localStorage 반영 → 새로고침(서버 동기화) 후에도 `2027-02-03` 유지.
  - 글자 크기 스트레스: 날짜 글자만 24px로 키워도 칸 폭·위치 그대로(넘침 0, 높이 52px).
- **WebKit 엔진은 이 호스트에 필요한 라이브러리(libgstreamer, libgtk-4, libicu74 등)가 없어 실행하지 못 했습니다**(`engines.webkit.ok=false`). 대신 iOS WebKit의 날짜 컨트롤 동작(네이티브 appearance일 때 `content-box` + 로케일 최소 너비 강제)을 흉내 낸 비교를 4개 폭에서 수행: 수정 전 소스(`git HEAD:index.html`)는 **넘침 26px(카드 테두리 밖 9px) 재현**, 수정 후는 `appearance:none`이라 흉내가 적용되지 않고 **넘침 0**. 실제 아이폰 Safari 실기기 화면 확인은 남아 있습니다.
- 기존 기능 무손상: 초대 코드 공유 E2E(`verify_share_e2e.py`, 로컬 mock) **55/55 통과**. 변경은 `index.html` `<style>`만(8줄 추가·2줄 수정), `api/`·`supabase/`·4개 모임 49회 시드·공유 코드 변경 없음.
- 스크린샷(`/workspace/browser/`): `sg-datefix-{360,375,390,430}-link-modal.png`(모임 날짜) · `sg-datefix-390-book-new-modal.png` · `sg-datefix-390-book-edit-modal.png` · `sg-datefix-390-club-add.png` · `sg-datefix-390-club-edit.png` · `sg-datefix-360-link-modal-largefont.png` · `sg-datefix-ios-sim-before-390.png`(수정 전·iOS 흉내 넘침 재현) · `sg-datefix-ios-sim-after-390.png`(수정 후) · 각 폭의 `-home/-clubs/-club-detail/-link-modal-empty`.

## 감상 칸 자동 모임 문구 제거 (2026-12-31)

- 제보: "지금 읽고 있는 책에서 모임책 등록하면, 감상 또는 기억하고 싶은 문장에 모임일정 시즌9 (@ 고전으로 여는세상 ) 1회 <— 이런 것이 기록이 된채로 등록되는데 왜그럴까? 습관이 영성이다도 마찬가지야".
- 원인: `모임 책에서 선택` 코드는 책 상태만 `reading`으로 바꿉니다. 문제는 2026-12-27 시드(`supabase/sg-seed-2027.json` · `sg_seed_state()`)의 49권 `book.note`에 모임 일정 안내 문구가 들어 있었고, 책 기록 모달의 `감상 또는 기억하고 싶은 문장` 칸이 같은 `note`를 보여 주기 때문입니다. (나무: `나무 다단계 모임일정 시즌9 (@ 고전으로 여는 세상) · N회` / 한국사: `인문고전독서지도사협회 · …` 3줄 / Mama Bear: `2027 CURRICULUM · …` 2줄 / 숲티처: `숲티처 모임 · 2027.01.03(일)`.)
- 수정:
  - **시드**: `supabase/sg-seed-2027.json` 과 `sg-migration-v1.sql` 내장 시드, 새 `supabase/sg-migration-v4-clean-seed-notes.sql`(`sg_seed_state()` 재정의)에서 49권 `book.note`를 빈 문자열로 둡니다. `links(date·portion)`·표지·상태·모임 4개·목표는 그대로입니다.
  - **기존 계정 정리(클라이언트 1회 마이그레이션)**: `index.html` `normalizeData()` → `cleanSeedNotes()` → `stripSeedNote()`. 서버·기기 상태를 불러올 때(`applyServerState`·`pullServerState`·`seed_merge`·`merge`·`join`·`pull`·백업 가져오기) `note` 첫 줄이 위 시드 자동 문구와 **정확히 같을 때만** 그 첫 줄과 시드가 만든 회차·조 안내 줄을 걷어 냅니다. 자동 문구 뒤에 사용자가 이어 쓴 글은 남기고, 자동 문구가 아닌 개인 메모는 건드리지 않습니다. 정리된 책이 있으면 서버에 자동 저장(`POST /api/state save`)합니다. 책 기록 모달도 `stripSeedNote()`를 거쳐 표시합니다.
  - **남은 안내 정보**: 일정 날짜·회차·분량·시간·Zoom·조/리더는 각 책 `links`(`date`·`portion`)에 이미 있어 중복 제거했습니다. 한국사 모임 조별 멤버 이름 명단만 `note`에만 있어 함께 제거됐습니다(한국사 일정 원문 사진에는 남아 있음).
  - `supabase/sg-migration-v4-clean-seed-notes.sql` 은 시드 함수만 바꾸는 선택 마이그레이션입니다(현재 DB에는 `SUPABASE_PAT` 없이 적용하지 않았고, 적용 전이라도 앱이 열릴 때 기존 자동 문구를 정리합니다). 재실행 안전.

## 검증 기록 (2026-12-31 · 감상 칸 자동 모임 문구 제거)

- 시드 확인: 책 49권 `note` 전부 빈 문자열, `note` 외 필드(모임 4개·links date/portion·표지·상태·권수·목표) 완전 동일. v1 내장 시드·v4 마이그레이션의 `sg_seed_state()` 도 `note` 49개 빈 값이고 자동 문구 0건.
- Playwright(로컬 mock 서버, 실제 DB 무접촉, 390px) `work/salmgalpi/verify_seed_note.py` **25/25 통과**(`seed-note-report.json`):
  - `stripSeedNote()` 단위: 기존 전미경 스냅샷의 자동 `note` 49권 → 전부 `''`. 자동 문구 뒤에 이어 쓴 사용자 글은 그 글만 남김, 직접 쓴 메모·비슷한 문장은 그대로.
  - 앱 열기 자동 정리: 예전 `note` 49권 상태를 서버에 저장 후 새로 열면 서버·localStorage의 자동 `note` 46권이 빈 값이 되고, 사용자 글 3권은 보존. `note` 외 상태·쪽·별점·links·표지·모임·목표 무손상. 이미 깨끗한 시드 상태에서는 불필요한 저장이 일어나지 않음(updated_at 동일).
  - 화면: 읽는 중 「습관이 영성이다」·`모임 책에서 선택`한 「사랑의 학교 1」의 `감상 또는 기억하고 싶은 문장` 칸이 비어 있음. 사용자가 감상을 저장하면 서버·새로고침 뒤에도 사용자 글만 유지. 사용자 감상이 있는 책은 그대로 표시.
  - 콘솔·페이지 오류 0.
- 회귀: 초대 코드 공유 E2E(`verify_share_e2e.py`, 로컬 mock) **55/55 통과**. `verify_picker.py` 는 기능 체크 전부 통과(53/57)이고 4건은 이번 변경과 무관한 기존 목 하네스 문제(`/api/share` 를 라우트하지 않아 `applyServerState → refreshShares()` 의 POST 가 501 콘솔 오류로 찍힘, 공유 기능 추가 이후 공통)입니다.

## 회원 탈퇴 (2026-12-31)

- **설정(⚙) 맨 아래 `회원 탈퇴`**: 기존 카드들과 구분되는 연한 붉은 위험 영역(`.danger-zone`, 테두리 `#e6cbc1`·제목/버튼 글자 `#ab4a3a`)에 버튼을 둡니다.
- 버튼을 누르면 **확인 모달(2중 확인)**: 경고문 *"탈퇴하면 내 독서 기록·책장·직접 만든 모임·공유 코드가 모두 삭제되며 되돌릴 수 없어요. 공유 모임에 참여 중인 다른 분의 책장 사본은 그대로 남아요."*, **현재 비밀번호** 입력칸(`type="password"`, 필수), `취소`(모달 닫기) / `영구 탈퇴`(빨간 버튼 `#ab4a3a`).
- **API `POST /api/auth {action:'deleteAccount', token, password}`** (`api/auth.js` + `api/_lib.js` `restDelete`·`withStatus`):
  1. 토큰으로 `sg_auth_me` → `user_id`·`username` 확인(없거나 만료면 `401 unauthorized`).
  2. `password` 누락 시 `400 password_required`.
  3. `sg_auth_login(username, password)`로 **비밀번호 재검증** — 틀리면 `403 wrong_password`(계정·세션·기록 그대로). 성공 시 발급되는 검증용 세션은 삭제가 실패한 경우에만 `sg_auth_logout`으로 정리합니다(삭제 성공 시 `sg_users` cascade로 함께 사라짐).
  4. `DELETE /rest/v1/sg_users?id=eq.<user_id>&select=id`(service_role) → FK `ON DELETE CASCADE`로 `sg_sessions`·`sg_user_state`·`sg_shared_clubs`(초대 코드)·`sg_shared_club_members` 자동 정리. 멤버가 자기 책장에 가져간 사본(자기 `sg_user_state`)은 그대로 남습니다.
  5. 응답 `{ok:true}` 또는 `{ok:false, code}`만 반환하며 비밀번호·토큰·내부 DB 정보는 담지 않습니다.
- **성공 화면**: `localStorage`의 토큰(`sg_token_v1`)·로컬 기록(`reading-seasons-v1`)·소유자(`sg_owner_v1`)·병합 확인 표시를 지우고 메모리 상태를 초기화한 뒤 로그인 화면으로 돌아가 토스트 `회원 탈퇴가 완료됐어요.` 를 보여 줍니다. 로컬 기록을 지웠으므로 다음에 다른 계정으로 로그인해도 예전 기기 기록 병합 안내가 뜨지 않습니다.
- **비밀번호 오류**: 모달 유지 + `비밀번호가 맞지 않아요.`(입력칸 비우고 다시 포커스), 빈 비밀번호는 `현재 비밀번호를 입력해 주세요.`, 그 밖의 오류는 `탈퇴 처리에 실패했어요. 잠시 후 다시 시도해 주세요.`

## 검증 기록 (2026-12-31 · 회원 탈퇴)

- 커밋 `4e36843`(회원 탈퇴 기능) → `main` push, GitHub Vercel 상태 `success`("Deployment has completed"), 배포 `index.html` SHA-256 `ead9ce925be5f44878e87e45253e9a04113a2b9068bba5a83d2164221bdd6f1f`(122,946 bytes)이 로컬과 일치, 배포 미러 정적 파일 39개 불일치 0·누락 0. `GET /` 200.
- **실제 배포 API + 실제 Supabase 검증 38/38 통과**(`work/salmgalpi/verify_delete_api_live.py`, `verify-delete-api-live-report.json`) — 테스트 전용 임시 계정 `delowner1611`(방장)·`delmember1611`(멤버):
  - `deleteAccount` 무토큰 → HTTP 401 `unauthorized`, 가짜 토큰 → 401, 비밀번호 누락 → 400 `password_required`, 틀린 비밀번호 → 403 `wrong_password`(응답 키 `ok`·`code`만, 입력 비밀번호 미포함). 틀린 뒤에도 A 계정·기록·공유 그대로(`me` ok·state 책 1권·공유 1개).
  - 정상 비밀번호 → HTTP 200 `{ok:true}`. 직후 첫 세션·다른 기기 세션 모두 `me` unauthorized, state 읽기/저장 unauthorized, 같은 아이디 로그인 `invalid_credentials`, 같은 아이디로 재가입하면 행이 완전히 지워져 가입 가능(그 프로브 계정도 즉시 `deleteAccount`로 삭제).
  - 방장 탈퇴 후: 멤버 B의 공유 목록 `joined` 0개(공유 모임·멤버십 cascade 정리), 이전 초대 코드 `not_found`, B는 계속 로그인 상태이며 자기 책(`mybook`)과 가져간 사본(`bk1` 제목·일정 유지, 방장 비밀 메모 없음) 그대로.
  - 남은 멤버 계정 B도 `deleteAccount` → `{ok:true}`, 토큰 무효, 로그인 불가. 종료 후 테스트 계정 3개 모두 로그인 `invalid_credentials` 확인.
- **UI 검증(Playwright 390px) — 로컬 목 27/27 · 배포 미러+실제 배포 API 27/27 통과**(`work/salmgalpi/verify_delete_ui.py`, `delete-ui-local-report.json`·`delete-ui-live-report.json`):
  - 설정 모달 마지막 카드가 위험 영역(`#fdf6f2` 바탕·테두리 `rgb(230,203,193)`·제목/버튼 글자 `rgb(171,74,58)`)이고 그 안에 `회원 탈퇴` 버튼. 390px 가로 넘침 없음.
  - 확인 모달: 제목 `회원 탈퇴`, 경고문 문구가 요구 문장과 정확히 일치, `#delPw` `type=password`·`required`, `취소` / `영구 탈퇴`(바탕 `rgb(171,74,58)`·흰 글자). `취소` → 모달 닫힘·로그인 유지·계정 살아 있음.
  - 빈 비밀번호 → `현재 비밀번호를 입력해 주세요.`(요청 없음), 틀린 비밀번호 → `비밀번호가 맞지 않아요.`(모달 유지·입력칸 비움·계정/기록 유지).
  - 정상 탈퇴 → 로그인 화면 복귀, 토스트 `회원 탈퇴가 완료됐어요.`, `sg_token_v1`·`reading-seasons-v1`·`sg_owner_v1`·`sg_merge_ok_v1_<아이디>` 모두 삭제, 모달 닫힘, 이전 토큰 `me`/state `unauthorized`, 같은 아이디 API·UI 로그인 모두 `아이디 또는 비밀번호가 맞지 않아요.`.
  - 앱 JS 콘솔·페이지 오류 0건. (HTTP 403 오류 응답 1건에 대해 Chromium이 자동으로 남기는 네트워크 로그 `Failed to load resource … 403` 만 있고, 의도한 오류 응답입니다.)
- **`전미경` 계정 무손상**: `deleteAccount`는 호출자 토큰의 `user_id` 행 하나만 `DELETE`합니다(다른 사용자 id를 인자로 받지 않음). 검증 후 가입 프로브 `signup:전미경` → `username_taken`(계정 존재 확인), 테스트 계정들 모두 로그인 불가. (SUPABASE_PAT 미사용으로 `sg_user_state` md5 직접 조회는 하지 않음.)
- 스크린샷(390px, `/workspace/browser/`): `sg-delete-local-*`·`sg-delete-live-*` — `-settings-bottom.png`(설정 맨 아래 위험 영역) · `-confirm-modal.png`(확인 모달) · `-wrong-password.png`(비밀번호 오류) · `-after-delete-login.png`(탈퇴 후 로그인 화면+토스트) · `-login-deleted-error.png`(삭제된 아이디 로그인 불가).

## 예스24 도서 검색 연동 (2026-12-31)

- 배경: 알라딘 OpenAPI는 2026-10-30 공식 종료되어, 도서 검색을 **예스24 오픈 API**(`https://apis.yes24.com`, OpenAPI 명세 `yes24-AX/yes24-openapi-samples` 의 `openapi/yes24-openapi-v1.json`·`docs/api-reference.md`)로 연동했습니다. 예스24 API 는 CORS 때문에 브라우저에서 직접 부를 수 없어 Vercel 서버 함수가 대신 호출합니다.
- **`api/books.js`** (`GET /api/books?q=<검색어>&mode=all|title|author|isbn&limit=10`):
  - 인증: 환경변수 `YES24_API_KEY` 를 예스24 요청 헤더 `X-Api-Key` 로만 보냅니다(응답·로그·프론트엔드 코드에 키 없음). 키가 없으면 예스24를 호출하지 않고 `503 {ok:false, code:'missing_key', results:[]}`.
  - 호출: `all`·`title`·`author` 는 `GET /v1/goods/itemList?query=…&category=ALL&sort=DEFAULT&page=1&pageSize=<limit×2, 최대 50>&detail=Y`(예스24 itemList 는 검색 필드를 따로 지정하는 파라미터가 없어 제목/작가 모드도 같은 `query` 로 검색). `isbn` 은 `GET /v1/goods/itemDetail?searchType=ISBN13&query=<13자리>&detail=Y` 이며 **ISBN10 은 ISBN13으로 변환**해 조회합니다(예: `8936434594` → `9788936434595`). 검색어는 `URLSearchParams` 로 인코딩합니다.
  - 정규화: 제목·저자·출판사·ISBN13(없으면 ISBN10)·쪽수(`detail=Y` 의 `pages`)·표지(`cover`, http→https)·출간연도(`publishDate` `YYYYMMDD` → `YYYY-MM-DD`)·`source:'YES24'`·상품 링크(`link`, http/https 만). `category=ALL` 결과에서 음반(CD)·DVD·Blu-ray·LP 등 비도서 상품과 빈 제목은 거릅니다.
  - 결과 없음: 예스24 `404`(`SEARCH_001` 검색 결과 없음 · `GOODS_002` ISBN 미매칭 등)은 오류가 아니라 **`200 {ok:true, source:'YES24', results:[]}`** 로 돌려줍니다.
  - 오류: 빈 검색어 `400 missing_query`, 100자 초과 `400 query_too_long`, 잘못된 mode/limit/ISBN `400 bad_mode`·`bad_limit`·`invalid_isbn`, GET 외 `405`. 예스24 인증 실패(401) `502 upstream_auth`, 400 `502 upstream_rejected`, 5xx·비정상 JSON `502 upstream_invalid`·`upstream_error`, 429 `503 rate_limited`, 연결 실패 `503 upstream_unavailable`, 8초 응답 없음 `504 upstream_timeout`.
- **`index.html` 책 등록 모달 도서 검색**:
  - 검색하면 `/api/books`(`limit=12`)를 먼저 호출해 **예스24 결과**를 보여 주고 출처를 `출처: YES24 · 판본과 표지를 확인해 주세요.` 로 표시합니다. 결과를 고르면 기존 `selectCatalogBook()` 이 제목·저자·출판사·ISBN·쪽수·표지(이미지 주소 포함)를 채우고 미리보기를 띄웁니다.
  - 예스24 결과가 **0건**이거나 `/api/books` 가 실패(`missing_key`·네트워크 오류·`5xx` 등)하면 **기존 Open Library 검색으로 자동 폴백**하고 `출처: Open Library · 판본과 표지를 확인해 주세요.` 와 함께 위에 안내 문구(`예스24에서 찾지 못해 Open Library에서 다시 찾았어요.` 또는 `예스24 검색을 지금 연결할 수 없어 Open Library에서 찾았어요.`)를 보여 줍니다. 둘 다 0건이면 기존 빈 결과 안내를 띄웁니다.
  - 통합 검색에서 ISBN(10/13자리)을 넣으면 ISBN 검색으로 보내고, `검색 기준: ISBN` 에 형식이 맞지 않는 값을 넣으면 `ISBN은 10자리 또는 13자리로 입력해 주세요.` 를 안내합니다. 검색어 입력칸은 서버 제한에 맞춰 `maxlength=100`.
  - 기존 `직접 등록 · 표지 사진 추가`, 모임 책 선택, 초대 코드 공유, 회원 탈퇴, 감상칸 정리, 날짜칸 CSS 는 그대로입니다.

## 검증 기록 (2026-12-31 · 예스24 도서 검색 — 로컬 mock)

- **실제 예스24 API 실측(키는 볼트에서 셸 환경변수로만 주입, 출력 마스킹)**: `GET /v1/goods/itemList?query=채식주의자&category=ALL&page=1&pageSize=3&detail=Y` → `200 success:true`, `data.items[0]` 은 `title:'채식주의자'`, `author:'한강 저'`, `publisher:'창비'`, `isbn13:'9788936434595'`, `isbn10:'8936434594'`, `pages:276`, `publishDate:'20220328'`, `cover:'https://image.yes24.com/goods/108422348/L'`, `goodsSortNm:'국내도서-소설/시/희곡'`, `goodsType:'도서'`. 없는 검색어 → `404 errorCode:'SEARCH_001'`. `itemDetail?searchType=ISBN13&query=9788936434595` → `200`, `data.items` 1건. ISBN10 을 ISBN13 자리에 넣으면 `404 GOODS_002` → 서버에서 변환 필요 확인. `query=BTS` 실측으로 음반 `goodsType:'CD'`·`'LP'`·`'Blu-ray'` 도 ISBN13 이 있는 상품이 섞여 나오는 것을 확인해 비도서 필터(`음반|뮤직|DVD|Blu-ray|CD|LP`)에 반영. 응답에 키 문자열 없음.
- **`api/books.js` 단위·통합 검증 46/46 통과**(`work/salmgalpi/yes24/verify_books_api.py`, `books-api-report.json`): Node 런타임 없이 Chromium(Playwright) 안에서 실제 `api/books.js`·`api/_lib.js` 를 그대로 실행해 모의 예스24 서버(OpenAPI `GoodsInfoPagedResultApiResponse` 구조 그대로, `work/salmgalpi/yes24/mock_yes24_server.py`)에 HTTP 요청. 키 미설정 503·호출 없음, 빈 검색어/공백/101자/100자 허용/bad mode·limit·ISBN/POST 405, 통합 검색 필터(CD·DVD·빈 제목 제외), 정규화 9필드·http→https·`javascript:` 링크 제거·YYYYMMDD 날짜 변환, 예스24 요청 파라미터(`category=ALL·sort=DEFAULT·page=1·pageSize=20·detail=Y`)와 `X-Api-Key` 헤더, limit 3/20 → pageSize 6/40, 작가·제목·특수문자 검색어 전달, ISBN13·ISBN10→ISBN13·하이픈 ISBN·`GOODS_002` 404 빈 배열, `SEARCH_001` 404 → 200 빈 배열, 500/429/400/비JSON/`success:false`/잘못된 키 401/연결 실패/응답 지연(504 upstream_timeout) 매핑, 응답·실패 응답에 키 없음.
- **Playwright 390×844 UI E2E 43/43 통과**(`work/salmgalpi/yes24/verify_books_ui.py`, `books-ui-report.json`): 로컬 목 사이트 + 페이지 fetch 가로채기로 **실제 `api/books.js`** 를 실행(모의 예스24 서버 호출), Open Library·표지는 고정 응답.
  - 통합 검색 '채식주의자' → 결과 5건, 카드에 제목·저자·출판사·연도·ISBN, `출처: YES24 · 판본과 표지를 확인해 주세요.`, `/api/books?q=…&mode=all&limit=12` 200, 예스24 성공 시 Open Library 호출 0. 첫 결과 선택 → 제목 `채식주의자`·저자 `한강 저`·출판사 `창비`·ISBN `9788936434595`·쪽수 `276`·표지 `https://image.yes24.com/goods/108422348/L`(미리보기 이미지 포함) 자동 채움·토스트 → 저장 후 기기 `localStorage`·서버 `GET /api/state` 에 반영.
  - 작가 `한강`(mode=author)·제목 `소년이 온다`(mode=title) → query 전달·결과 표시. ISBN13 `9788936434595` → itemDetail 1건·선택 시 ISBN/쪽수 채움. 통합 검색에 ISBN10 `8936434594` → `/api/books?q=9788936434595&mode=isbn` 변환 조회. 잘못된 ISBN 은 안내만.
  - 예스24 0건(`없는책예스24`) → `/api/books` `200 {ok:true, results:[]}` → Open Library 자동 폴백·안내 문구·`출처: Open Library`·선택 시 폴백 값 채움. `missing_key`(키 미설정)·`/api/books` 네트워크 오류·예스24 500(`upstream_error`) 모두 Open Library 폴백 확인. 둘 다 0건(`완전없는책`) → `검색 결과가 없어요…` 안내. 직접 등록 경로·모임 책 선택(`읽는 중` 전환)·모임 탭 초대 코드 공유 영역·목표 탭·설정 회원 탈퇴 버튼·390px 가로 넘침 없음·앱 JS 오류 0건.
  - 스크린샷(390px, `/workspace/browser/`): `sg-books-390-yes24-results.png` · `sg-books-390-filled-form.png` · `sg-books-390-fallback.png` · `sg-books-390-home.png`.
- **기존 기능 회귀(로컬 mock)**: 감상칸 자동 문구 제거 `verify_seed_note.py` **25/25**, 회원 탈퇴 UI `verify_delete_ui.py` **27/27**, 모임 초대 코드 공유 `verify_share_e2e.py` **55/55**, 모임 책 선택 `verify_picker.py` 53/57(기능 체크 전부 통과, 4건은 README 에 적힌 기존 목 하네스 `/api/share` 501 콘솔 문제), 날짜칸 CSS `verify_date_overflow.py` 220/224(현재 페이지 CSS 검사는 전부 통과, 4건은 Chromium 이 헤드리스에서 `appearance:none` 만 보고해 '수정 전' 재현 fixture 의 iOS 흉내가 적용되지 않는 기존 환경 문제).

## 검증 기록 (2026-12-31 · 예스24 도서 검색 — 실서버 배포)

- **환경변수**: Vercel `salmgalpi` 프로젝트(`prj_5uWrMPR1CLJSQF53xLfWmJTsAlN4`, 팀 `alicia-bca3`) Environment Variables 에 `YES24_API_KEY`(type `encrypted`, target `production`·`preview`, id `f2sAPzkWpQnraIU5`) 등록. 키 값은 Vercel 에만 있고 저장소·문서·로그·응답 어디에도 없음(응답 문자열에 키 미포함 검증).
- **배포**: 커밋 `306c4a7` → `main` push, GitHub Vercel 상태 `success`. `GET https://salmgalpi.vercel.app/` **200**, 배포 `index.html` SHA-256 `5b1b0790f83152fb0992c0983da4e6a833efdceded621cebe1a4c7954aa3a9df`(124,894 bytes)이 로컬과 일치. 배포본 정적 파일 미러 39개 **불일치 0·누락 0**.
- **실서버 API 검증 24/24 통과**(`work/salmgalpi/yes24/verify_books_api_live.py`, `books-api-live-report.json`) — 배포된 `https://salmgalpi.vercel.app/api/books` + 실제 예스24 키:
  - 제목 `채식주의자`(mode=all, limit=12) → 200 `{ok:true, source:'YES24'}` **12건**. 첫 결과 `{title:'채식주의자', author:'한강 저', publisher:'창비', isbn:'9788936434595', pages:276, cover:'https://image.yes24.com/goods/108422348/L', year:'2022-03-28', source:'YES24', link:'https://www.yes24.com/product/goods/108422348'}`. 모든 결과가 표준 9필드·https 표지/링크·`YYYY-MM-DD` 출간일. (세트 상품 6건은 예스24 쪽에 ISBN13 이 비어 있어 `isbn:''`.)
  - 저자 `한강`(mode=author) → 12건, 저자에 한강 포함. 제목 `소년이 온다`(mode=title) → 첫 제목에 포함. ISBN13 `9788936434595`(mode=isbn) → 정확히 1건(쪽수·출판사·표지 채움). ISBN10 `8936434594` → ISBN13 변환 조회 1건. limit=3 → 3건. 특수문자 `해리 포터`, `해리 포터 & "아즈카반" #1 + 100%` → 200.
  - 결과 없음: `ㅇㅈㄷㅇㅈㄷ없는책9988` → **200 `{ok:true, source:'YES24', results:[]}`**, 없는 ISBN `9780000000000` → 200 빈 배열. 빈 검색어 `400 missing_query` · 101자 `400 query_too_long` · `mode=foo` `400 bad_mode` · `mode=isbn&q=12345` `400 invalid_isbn` · `limit=99` `400 bad_limit` · POST `405 method_not_allowed`. 모든 응답에 키·`X-Api-Key`·`process.env` 없음. `GET /api/books.js` 는 서빙되지 않음(400).
- **실서버 화면 E2E 27/27 통과**(`work/salmgalpi/yes24/verify_books_ui_live.py`, `books-ui-live-report.json`) — 이 샌드박스 Chromium 은 실제 HTTPS 에서 NSS DB 오류로 종료되어, 배포본 정적 파일은 내려받아 로컬 HTTP 미러(39개 SHA 일치)로 서빙하고 `/api/*` 는 **실제 배포 Vercel 함수**로, 표지 이미지·Open Library 요청은 파이썬이 HTTPS 로 받아 전달(테스트 하네스 한정). 임시 계정 `bkui…` 가입 → 확인 후 회원 탈퇴로 삭제(로그인 불가 확인).
  - 책 등록 모달에서 `채식주의자` 검색 → 결과 카드 12건(실제 표지 이미지 표시), `출처: YES24 · 판본과 표지를 확인해 주세요.`, 폴백 안내 없음.
  - 첫 결과 선택 → 제목 `채식주의자` · 저자 `한강 저` · 출판사 `창비` · ISBN `9788936434595` · 쪽수 `276` · 표지 `https://image.yes24.com/goods/108422348/L` 자동 채움 + 실제 표지 미리보기 로드 + 토스트 `도서 정보를 불러왔어요. 확인 후 저장해 주세요.` → 저장 후 서버 `GET /api/state` 에 출판사·ISBN·쪽수·표지 반영, 홈에 표시.
  - 작가 `한강` → 12건(저자에 한강) · 제목 `소년이 온다` → 첫 결과 그 제목 · ISBN `9788936434595` → 1건 선택 시 ISBN `9788936434595`·쪽수 `276`·출판사 `창비` 채움.
  - 뜻 없는 검색어 `ㅇㅈㄷㅇㅈㄷ없는책9988` → 예스24 0건 → 실제 Open Library 폴백 후 둘 다 0건이라 `검색 결과가 없어요. 국내 도서는 일부 검색되지 않을 수 있어요. 직접 등록해 주세요.` 표시.
  - 배포 화면 기존 기능: 모임 책 선택 모달 → `모임 시험 책` 선택 시 서버 상태 `reading` 전환 · 모임 탭 초대 코드 공유 영역 · 설정 모달 `회원 탈퇴` 버튼 · 390px 가로 넘침 0 · 앱 JS 콘솔·페이지 오류 0건.
  - 스크린샷(390px, `/workspace/browser/`): `sg-books-live-390-results.png`(실제 예스24 결과+표지) · `sg-books-live-390-filled-form.png`(자동 채움+표지 미리보기) · `sg-books-live-390-isbn-result.png` · `sg-books-live-390-empty-result.png` · `sg-books-live-390-home.png`.

## 폴더 구성

| 파일 | 내용 |
| --- | --- |
| `index.html` | 화면·스타일·스크립트 전체 (단일 파일, 로그인·서버 동기화·예스24 도서 검색(Open Library 폴백) 포함) |
| `api/` | Vercel Serverless 함수 — `_lib.js`(공용 RPC·REST DELETE `restDelete`·`withStatus`), `auth.js`(계정·회원 탈퇴), `state.js`(기록 동기화·병합), `share.js`(모임 초대 코드 공유), `books.js`(예스24 도서 검색 프록시) |
| `supabase/` | `sg-migration-v1.sql`(스키마·RPC·시드 내장), `sg-migration-v2-empty-signup.sql`(빈 가입 전환 · 시드 전용 차단), `sg-migration-v3-club-share.sql`(모임 초대 코드 공유·참여), `sg-migration-v4-clean-seed-notes.sql`(시드 책 note 자동 문구 제거 · 선택 적용), `sg-seed-2027.json`(기본 일정 원본) |
| `covers/` | 2027 독서모임 도서 표지 29장(나무 9 · 한국사 10 · Mama Bear 9 · 숲티처 1) |
| `manifest.json` | 홈 화면 앱 정보 (이름·아이콘·테마 색) |
| `icons/` | `apple-touch-icon.png`, `icon-192.png`, `icon-512.png`, `favicon-32.png`, `favicon.ico` |
| `fonts/` | `GowunBatang-400.woff2`, `GowunBatang-700.woff2`, `RIDIBatang.woff2` |
| `screenshots/` | 검증 스크린샷 (저장소에는 포함하지 않음) |

## 데이터 구조 (`localStorage` · `reading-seasons-v1`)

```json
{
  "demo": false,
  "goals": { "2026": 30 },
  "clubs": [{ "id": "c1", "name": "인문고전 연구모임", "year": 2027 }],
  "books": [{
    "id": "b1", "title": "도미니언", "author": "톰 홀랜드",
    "publisher": "", "isbn": "",
    "status": "reading", "pages": 500, "page": 120,
    "doneDate": "", "cover": "", "note": "", "rating": 0,
    "color": 0, "links": [{ "club": "c1", "date": "2027-01-15", "portion": "1~3장",
      "question": "", "submitted": false, "attended": false, "discussion": "" }]
  }]
}
```

상태값은 `todo`(읽을 책) / `reading`(읽는 중) / `done`(읽은 책) 세 가지입니다.

## 검증 기록 (2027-01-01) — 다가오는 독서모임 4주 필터

- `endOfNextMonth()` → `upcomingRangeEnd(d=new Date())`(`new Date(d.getFullYear(), d.getMonth(), d.getDate()+28)` 로컬 날짜 기준)로 교체. `home()` 의 `let upcomingEnd=upcomingRangeEnd();` 외 다른 탭(모임 상세·책장·`읽기를 기다리는 책`·`모임 책 선택`·초대 코드 미리보기) 변경 없음.
- 로컬 검증 `work/salmgalpi/verify_upcoming_4weeks.py` (Playwright clock 고정, `/api/state`·`/api/share` 라우트 mock — 실 DB 무접촉) **22/22 통과**. 결과 `work/salmgalpi/upcoming-4weeks-report.json`.
  - 헬퍼 단위 21건: 2027-01-01→2027-01-29 · 2027-01-31→2027-02-28 · 2027-12-15→2028-01-12 · 2028-02-01→2028-02-29 · 2028-02-20→2028-03-19 · 2026-12-28→2027-01-25 등.
  - 실제 스냅샷 2027-01-01: 01.03 습관이 영성이다(D-2) → 01.05 사랑의 학교 1(D-4) → 01.12 고래 233마리(D-11) → 01.19 옹주의 결혼식(D-18) → 01.22 죄를 말하다 1/3(D-21) → 01.26 한국사 편지 1(D-25) 6건, 2/2 별 1/2 이상 제외.
  - 실제 스냅샷 2026-12-28: 12/29 ~ 1/22 6건, 1/26(D-29) 제외.
  - 합성 경계 2027-01-01: 2026-12-31·2027-01-01(D-0)·01-02(D-1)·01-28(D-27)·01-29(D-28) 포함 / 01-30(D-29)·01-31(D-30)·02-28·03-01 제외 · D-day `D-Day`/`D-28` 표시 · `읽기를 기다리는 책` 은 4주 밖(D-29·D-30) 책도 그대로 포함.
  - 윤년 2028-02-20 → 2/20·3/18·3/19 포함, 2/19·3/20 제외. 연말 2027-12-31 → 12/31·2028-01-27·01-28 포함, 12/30·01-29 제외. 빈 책장 안내 유지. 콘솔/페이지 오류 0, 390px 가로 넘침 없음.
- 스크린샷(390px, `browser/`): `salmgalpi-home-upcoming-4weeks-2027-01-01-390.png` (전체 페이지 `…-390-full.png`).
- 배포: 커밋 `c3a4abb` → `main` push → GitHub Vercel 상태 `success`("Deployment has completed"). `GET https://salmgalpi.vercel.app/` **200**, 배포 `index.html` SHA-256 `639ff4ff41f21cf9a0af9a4a40894a391e94b5adea53738233c47db8cf3c846a` 가 로컬과 일치, `upcomingRangeEnd`(+28) 포함 · `endOfNextMonth` 0건.
- 배포 HTML 로 다시 만든 미러(`work/salmgalpi/deploy-mirror-2027-01-01`, `/api/*` mock)에서 같은 22개 검사 **22/22 통과**(`work/salmgalpi/upcoming-4weeks-live-mirror-report.json`). 스크린샷 `browser/salmgalpi-home-upcoming-4weeks-live-2027-01-01-390.png`.
