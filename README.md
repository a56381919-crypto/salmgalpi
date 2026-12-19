# 삶,갈피 — READING JOURNAL

올해 독서 목표와 책장, 독서모임 기록을 한곳에 모은 **삶,갈피** 웹앱입니다.
따뜻한 오트밀·크림 바탕에 딥 포레스트 그린 포인트, 책 표지 카드(✦ ✿ ◇ ❧ ✴ ❦)와
명조 계열 글꼴로 차분하게 읽히는 독서 저널입니다.

- 배포 주소: https://salmgalpi.vercel.app (Vercel `alicia-bca3` 팀)
- GitHub 저장소: https://github.com/a56381919-crypto/salmgalpi
- 기기 저장: 이 브라우저의 `localStorage` 키 `reading-seasons-v1` 에 자동 저장 (서버 없음)
- 처음 열면 시안과 같은 **예시 책장** 상태로 시작하고, 상단 안내의 `빈 책장 시작` 으로 빈 책장을 만들 수 있습니다.

## 탭 구성

| 탭 | 내용 |
| --- | --- |
| **홈** | 예시 책장 안내 · 올해 목표(완독/목표 권수) · 읽은 책/읽을 책/읽는 중 · 다가오는 독서모임 · 읽기를 기다리는 책 · 지금 읽고 있는 책 |
| **책장** | 상태별 필터(읽을 책 / 읽는 중 / 읽은 책) · 제목·저자 검색 · 표지형/목록형 전환 · 책 상세 열기 |
| **등록** | 새 책 등록 모달 (제목·저자·독서 상태·완독일·전체/읽은 페이지·표지 URL·별점·감상 메모·독서모임 연결) |
| **목표** | 연도 선택 · 연간 목표 링(달성률/남은 권수) · 목표 수정 · 월별 완독 막대그래프 · 전체/개인/모임 완독 통계 · 올해 읽은 책 |
| **모임** | 독서모임 카드 · 새 모임 추가/수정/삭제 · 모임 상세의 모임 책장 · 모임 기록(날짜·분량·발제 질문·질문 제출/참석 확인·나눔 기록·독서 상태) |

## 주요 동작

- **책 상세 보기**(책 기록 모달): 쪽수·진행률 업데이트, 상태 변경(읽을 책 → 읽는 중 → 읽은 책), 완독일 기록, 별점, 감상/문장 메모, 표지 이미지 URL, 독서모임 연결 수정, 삭제.
  - 읽은 페이지가 전체 페이지보다 많으면 저장하지 않고 안내합니다.
  - 같은 제목·저자의 책이 이미 있으면 중복 등록하지 않고, 새로 고른 독서모임만 기존 책에 연결합니다.
  - 상태를 `읽은 책` 으로 바꾸면 완독일(기본 오늘)이 기록되고, 전체 페이지가 있을 때 읽은 페이지가 전체 페이지로 맞춰집니다.
- **모임 상세**: 모임별 책 목록을 날짜 순으로 보여 주고, `기록` 에서 모임 날짜·읽을 분량·발제 질문·제출/참석 여부·나눔 기록·독서 상태를 편집합니다.
- **설정(⚙)**: 기록 백업 다운로드(`salmgalpi-backup-YYYY-MM-DD.json`), 백업 파일 불러오기(형식 검증 후 교체), 책장 전체 비우기.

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

## 폴더 구성

| 파일 | 내용 |
| --- | --- |
| `index.html` | 화면·스타일·스크립트 전체 (단일 파일) |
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
    "status": "reading", "pages": 500, "page": 120,
    "doneDate": "", "cover": "", "note": "", "rating": 0,
    "color": 0, "links": [{ "club": "c1", "date": "2027-01-15", "portion": "1~3장",
      "question": "", "submitted": false, "attended": false, "discussion": "" }]
  }]
}
```

상태값은 `todo`(읽을 책) / `reading`(읽는 중) / `done`(읽은 책) 세 가지입니다.
