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
| **홈** | 통합 초록 개요 카드(나의 독서 생활 · 올해 목표/읽은 책/읽을 책/읽는 중) · 다가오는 독서모임(오늘~다음 달 말일 일정 전부, 날짜순 · D-day 배지) · 지금 읽고 있는 책(완독 버튼 · 모임 책에서 선택 가능) · 읽기를 기다리는 책(다가오는 모임 날짜순 최대 6권) |
| **책장** | 상태별 필터(읽을 책 / 읽는 중 / 읽은 책) · 제목·저자 검색 · 표지형/목록형 전환 · 책 상세 열기 |
| **등록** | 새 책 등록 모달 — **도서 검색**(Open Library · 통합/책 제목/작가/ISBN) 또는 직접 등록 (제목·저자·출판사·ISBN·표지 사진/이미지 주소·독서 상태·완독일·전체/읽은 페이지·별점·감상 메모·독서모임 연결) |
| **목표** | 연도 선택 · 연간 목표 링(달성률/남은 권수) · 목표 수정 · 월별 완독 막대그래프 · 전체/개인/모임 완독 통계 · 올해 읽은 책 |
| **모임** | 독서모임 카드 · 새 모임 추가/수정/삭제 · 모임 상세의 모임 책장 · 모임 기록(날짜·분량·발제 질문·질문 제출/참석 확인·나눔 기록·독서 상태) |

## 주요 동작

- **도서 검색 등록**: 새 책 등록 모달에서 Open Library로 제목·작가·ISBN을 검색해 결과를 고르면 제목·저자·출판사·ISBN·쪽수·표지가 자동으로 채워집니다. 결과가 없거나 국내 도서는 `직접 등록 · 표지 사진 추가` 로 이어서 입력합니다.
- **표지 사진**: `사진 선택` 으로 고른 이미지는 최대 360×540 JPEG로 줄여 브라우저 저장소에 저장하고, `이미지 주소로 등록` 으로 URL 표지도 쓸 수 있습니다. `표지 제거` 로 지울 수 있습니다.
- **책 상세 보기**(책 기록 모달): 출판사·ISBN, 쪽수·진행률 업데이트, 상태 변경(읽을 책 → 읽는 중 → 읽은 책), 완독일 기록, 별점, 감상/문장 메모, 표지 사진/주소, 독서모임 연결 수정, 삭제.
  - 읽은 페이지가 전체 페이지보다 많으면 저장하지 않고 안내합니다.
  - 같은 ISBN 이거나 같은 제목·저자의 책이 이미 있으면 중복 등록하지 않고, 새로 고른 독서모임만 기존 책에 연결합니다.
  - 상태를 `읽은 책` 으로 바꾸면 완독일(기본 오늘)이 기록되고, 전체 페이지가 있을 때 읽은 페이지가 전체 페이지로 맞춰집니다.
  - 저장 공간이 부족하면 저장하지 않고 표지를 줄이거나 백업 후 정리하라는 안내를 보여 줍니다.
- **완독 버튼**(홈 `지금 읽고 있는 책` 카드 · 책장 목록형): `reading` 카드 오른쪽 위의 `✓ 완독` 을 누르면 책 상세를 열지 않고(`event.stopPropagation()`) 바로 `status: 'done'`, `doneDate`(비어 있으면 오늘, 있으면 유지), 전체 페이지가 있으면 `page = pages` 로 바꾸고 `save()` 로 동기화한 뒤 홈을 다시 그립니다. 토스트 `『책 제목』 완독! 읽은 책으로 옮겼어요.`
- **모임 상세**: 모임별 책 목록을 날짜 순으로 보여 주고, `기록` 에서 모임 날짜·읽을 분량·발제 질문·제출/참석 여부·나눔 기록·독서 상태를 편집합니다.
- **설정(⚙)**: 내 계정·동기화 상태, 기록 백업 다운로드(`salmgalpi-backup-YYYY-MM-DD.json`, 서버에도 저장), 백업 파일 불러오기(형식 검증 후 교체·서버에도 저장), **2027 독서모임 일정 불러오기(4개 모임 · 49회)** (`전미경` 계정에서만 표시) — 빠진 일정만 기존 책을 건드리지 않고 병합, 책장 전체 비우기, 비밀번호 변경, 로그아웃.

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
| `POST /api/auth` | `signup`(가입 + **빈 책장** `{demo:false,goals:{},clubs:[],books:[]}`) · `login` · `logout` · `me` · `changePassword` |
| `GET /api/state` | `Authorization: Bearer <token>` — 최신 기록 불러오기(상태 행이 없으면 빈 책장으로 생성) |
| `POST /api/state` | `{action:'save', token, data}` 저장 · `{action:'merge', token, data}` 기기 기록 안전 병합(상태 행이 없으면 빈 책장 기준) · `{action:'seed_merge', token}` 기본 일정 병합(**`전미경` 계정 전용**, 다른 계정은 `{ok:false,code:'forbidden'}`) |

- 환경변수(서버에만 존재, 클라이언트 비노출): `SUPABASE_URL`(`https://nwvnwhucpfjuplectnij.supabase.co`), `SUPABASE_SERVICE_ROLE_KEY` — Vercel `salmgalpi` 프로젝트의 production/preview/development에 등록.
- Supabase 스키마: `supabase/sg-migration-v1.sql` · `supabase/sg-migration-v2-empty-signup.sql`(둘 다 여러 번 실행해도 안전). 기존 `studies`·`hy_*`·`mt_*` 객체는 건드리지 않습니다.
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

- **다가오는 독서모임**: 4건 제한을 없애고 `today()` 이상 ~ **다음 달 말일**(`endOfNextMonth()`, 예: 2026-12-28 → 2027-01-31, 2028-01-10 → 2028-02-29)까지의 모든 독서모임 일정을 날짜순으로 표시합니다. 2026-12-28 기준 12/29 ~ 1/26 7건이 나오고 2월 일정은 다음 달(1월)이 끝난 뒤에 보입니다.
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

## 폴더 구성

| 파일 | 내용 |
| --- | --- |
| `index.html` | 화면·스타일·스크립트 전체 (단일 파일, 로그인·서버 동기화·Open Library 도서 검색 포함) |
| `api/` | Vercel Serverless 함수 — `_lib.js`(공용), `auth.js`(계정), `state.js`(기록 동기화·병합) |
| `supabase/` | `sg-migration-v1.sql`(스키마·RPC·시드 내장), `sg-migration-v2-empty-signup.sql`(빈 가입 전환 · 시드 전용 차단), `sg-seed-2027.json`(기본 일정 원본) |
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
