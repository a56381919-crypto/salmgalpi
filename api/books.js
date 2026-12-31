/* 삶,갈피 도서 검색 — 예스24 오픈 API 프록시 (Vercel 서버리스 함수)
 *
 * GET /api/books?q=<검색어>&mode=all|title|author|isbn&limit=10
 *
 * - 예스24 오픈 API(https://apis.yes24.com)는 CORS 때문에 브라우저에서 직접 부를 수 없어
 *   이 서버 함수가 대신 호출하고, 앱이 쓰는 표준 도서 형태로 정규화해 돌려줍니다.
 * - API 키는 서버 환경변수 YES24_API_KEY 에만 있습니다. 응답·로그·클라이언트 코드에 담지 않습니다.
 * - 키가 없거나 예스24 에 장애가 있으면 ok:false 와 HTTP 5xx 를 돌려주고, 앱은 Open Library 로 폴백합니다.
 *
 * 성공       200 { ok:true, source:'YES24', results:[{ title, author, publisher, isbn, pages, cover, year, source:'YES24', link }] }
 * 결과 없음  200 { ok:true, source:'YES24', results:[] }   (예스24 404 SEARCH_001 / GOODS_001 / GOODS_002)
 * 잘못된 요청 400 { ok:false, code:'missing_query'|'query_too_long'|'bad_mode'|'bad_limit'|'invalid_isbn', results:[] }
 * 키 없음    503 { ok:false, code:'missing_key', results:[] }
 * 예스24 장애 502 upstream_auth|upstream_rejected|upstream_error|upstream_invalid
 *             503 rate_limited|upstream_unavailable · 504 upstream_timeout
 *
 * 예스24 itemList 는 제목/작가를 따로 지정하는 파라미터가 없어(검색어 query 하나) mode=title·author 도
 * 같은 query 로 검색합니다. mode=isbn 은 itemDetail(searchType=ISBN13)로 정확히 한 권을 찾습니다.
 * ISBN-10 은 ISBN-13 으로 바꿔 조회합니다. 상세(pages)는 detail=Y 로 받습니다.
 */
'use strict';

const L = require('./_lib.js');

const DEFAULT_LIMIT = 10;
const MAX_LIMIT = 20;
const MAX_QUERY = 100;
const MODES = ['all', 'title', 'author', 'isbn'];
const EMPTY_CODES = { SEARCH_001: 1, GOODS_001: 1, GOODS_002: 1 };

function apiBase() {
  return String(process.env.YES24_API_BASE_URL || 'https://apis.yes24.com').replace(/\/+$/, '');
}

function timeoutMs() {
  const n = Number(process.env.YES24_TIMEOUT_MS);
  return Number.isFinite(n) && n >= 100 ? Math.min(n, 15000) : 8000;
}

function param(req, name) {
  try {
    return new URL(String((req && req.url) || '/'), 'http://localhost').searchParams.get(name) || '';
  } catch (e) {
    return '';
  }
}

function cleanQuery(v) {
  // 제어문자를 걷어 내고 연속 공백을 하나로 줄입니다.
  return String(v == null ? '' : v).replace(/[\u0000-\u001f\u007f]/g, ' ').replace(/\s+/g, ' ').trim();
}

function normalizeISBN(v) {
  return String(v == null ? '' : v).toUpperCase().replace(/[\s-]/g, '');
}

function isbn10To13(isbn10) {
  const core = '978' + isbn10.slice(0, 9);
  let sum = 0;
  for (let i = 0; i < 12; i += 1) sum += Number(core[i]) * (i % 2 === 0 ? 1 : 3);
  const check = (10 - (sum % 10)) % 10;
  return core + String(check);
}

function toIsbn13(raw) {
  const s = normalizeISBN(raw);
  if (/^\d{13}$/.test(s)) return s;
  if (/^\d{9}[\dX]$/.test(s)) return isbn10To13(s);
  return '';
}

function httpsUrl(v) {
  const s = String(v == null ? '' : v).trim();
  return /^https?:\/\//i.test(s) ? s.replace(/^http:/i, 'https:') : '';
}

/* 예스24 publishDate 는 '20220328'(YYYYMMDD) 형식 — 화면 표시용 'YYYY-MM-DD' 로 맞춥니다. */
function formatDate(v) {
  const s = String(v == null ? '' : v).trim();
  const compact = /^(\d{4})(\d{2})(\d{2})$/.exec(s);
  if (compact) return compact[1] + '-' + compact[2] + '-' + compact[3];
  const dashed = /^(\d{4})-(\d{2})-(\d{2})/.exec(s);
  if (dashed) return dashed[1] + '-' + dashed[2] + '-' + dashed[3];
  return s.slice(0, 10);
}

function failure(status, code) {
  return L.withStatus(status, { ok: false, source: 'YES24', code: code, results: [] });
}

function emptyResult() {
  return { ok: true, source: 'YES24', results: [] };
}

/* 예스24 상품 한 건 → 앱 표준 도서 형태 */
function bookFromItem(it) {
  if (!it || typeof it !== 'object') return null;
  const title = String(it.title == null ? '' : it.title).replace(/\s+/g, ' ').trim();
  if (!title) return null;
  const isbn = normalizeISBN(it.isbn13 || it.isbn10 || '');
  return {
    title: title,
    author: String(it.author == null ? '' : it.author).trim(),
    publisher: String(it.publisher == null ? '' : it.publisher).trim(),
    isbn: /^(?:\d{13}|\d{9}[\dX])$/.test(isbn) ? isbn : '',
    pages: Math.max(0, Math.floor(Number(it.pages) || 0)),
    cover: httpsUrl(it.cover),
    year: formatDate(it.publishDate),
    source: 'YES24',
    link: httpsUrl(it.link)
  };
}

/* category=ALL 결과에서 음반·DVD·영화 같은 비(非)도서 상품을 거릅니다. */
function isBookItem(it) {
  if (!it || typeof it !== 'object') return false;
  const sort = String(it.goodsSortNm == null ? '' : it.goodsSortNm);
  const type = String(it.goodsType == null ? '' : it.goodsType);
  const label = sort + ' ' + type;
  if (/음반|뮤직|DVD|Blu-?ray|영화|\bCD\b|\bLP\b/i.test(label)) return false;
  if (normalizeISBN(it.isbn13 || it.isbn10 || '')) return true;
  return /도서|책|eBook/i.test(label);
}

/* 예스24 호출 — 키는 요청 헤더에만 실리고 어떤 반환값에도 담기지 않습니다. */
async function askYes24(path, key) {
  const controller = new AbortController();
  const timer = setTimeout(function () { controller.abort(); }, timeoutMs());
  try {
    const r = await fetch(apiBase() + path, {
      method: 'GET',
      headers: { 'X-Api-Key': key, Accept: 'application/json' },
      signal: controller.signal
    });
    const text = await r.text();
    let body = null;
    try { body = text ? JSON.parse(text) : null; } catch (e) { body = null; }
    return { status: r.status, body: body };
  } catch (e) {
    const aborted = !!(e && (e.name === 'AbortError' || e.code === 20 || e.name === 'TimeoutError'));
    return { error: aborted ? 'timeout' : 'network' };
  } finally {
    clearTimeout(timer);
  }
}

/* 예스24 응답을 공통 결과로 바꿉니다. 성공이면 items 배열, 실패면 실패 응답 객체. */
function readYes24(r) {
  if (r.error) {
    return { fail: r.error === 'timeout' ? failure(504, 'upstream_timeout') : failure(503, 'upstream_unavailable') };
  }
  const status = r.status;
  const body = r.body;
  const code = body && typeof body === 'object' ? String(body.errorCode || '') : '';
  if (status === 404 || EMPTY_CODES[code]) return { items: [] };
  if (status === 401 || status === 403) return { fail: failure(502, 'upstream_auth') };
  if (status === 429) return { fail: failure(503, 'rate_limited') };
  if (status === 400) return { fail: failure(502, 'upstream_rejected') };
  if (status < 200 || status >= 300) return { fail: failure(502, 'upstream_error') };
  if (!body || body.success !== true || !body.data || typeof body.data !== 'object') {
    return { fail: failure(502, 'upstream_invalid') };
  }
  if (Array.isArray(body.data.items)) return { items: body.data.items };
  // 상품 상세(itemDetail)가 단건을 data.data 또는 data 로 돌려주는 경우도 받아 줍니다.
  if (body.data.data && typeof body.data.data === 'object' && !Array.isArray(body.data.data)) return { items: [body.data.data] };
  if (body.data.title || body.data.itemId) return { items: [body.data] };
  return { items: [] };
}

module.exports = L.handle(async function (body, req) {
  const key = String(process.env.YES24_API_KEY || '').trim();
  if (!key) return failure(503, 'missing_key');

  const q = cleanQuery(param(req, 'q'));
  if (!q) return failure(400, 'missing_query');
  if (Array.from(q).length > MAX_QUERY) return failure(400, 'query_too_long');

  const mode = (param(req, 'mode') || 'all').trim().toLowerCase();
  if (MODES.indexOf(mode) === -1) return failure(400, 'bad_mode');

  let limit = DEFAULT_LIMIT;
  const limitRaw = param(req, 'limit').trim();
  if (limitRaw !== '') {
    if (!/^\d+$/.test(limitRaw)) return failure(400, 'bad_limit');
    limit = Number(limitRaw);
    if (limit < 1 || limit > MAX_LIMIT) return failure(400, 'bad_limit');
  }

  if (mode === 'isbn') {
    const isbn13 = toIsbn13(q);
    if (!isbn13) return failure(400, 'invalid_isbn');
    const params = new URLSearchParams({ searchType: 'ISBN13', query: isbn13, detail: 'Y' });
    const read = readYes24(await askYes24('/v1/goods/itemDetail?' + params.toString(), key));
    if (read.fail) return read.fail;
    const results = read.items.map(bookFromItem).filter(Boolean).slice(0, 1);
    return { ok: true, source: 'YES24', results: results };
  }

  // all · title · author — 예스24 상품 검색(전체 카테고리에서 도서만 추림)
  // 도서가 아닌 상품을 걸러 낸 뒤에도 limit 만큼 채우도록 limit 의 두 배(최대 50)를 요청합니다.
  const pageSize = Math.min(50, Math.max(limit * 2, limit));
  const params = new URLSearchParams({
    query: q,
    category: 'ALL',
    sort: 'DEFAULT',
    page: '1',
    pageSize: String(pageSize),
    detail: 'Y'
  });
  const read = readYes24(await askYes24('/v1/goods/itemList?' + params.toString(), key));
  if (read.fail) return read.fail;
  const results = read.items.filter(isBookItem).map(bookFromItem).filter(Boolean).slice(0, limit);
  return { ok: true, source: 'YES24', results: results };
}, { methods: ['GET'] });
