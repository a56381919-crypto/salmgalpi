/* 공용 도우미 — Vercel 서버리스 함수 전용 (환경변수는 서버에만 있고 클라이언트에 노출되지 않습니다) */
'use strict';

const SB = String(process.env.SUPABASE_URL || '').replace(/\/+$/, '');
const KEY = String(process.env.SUPABASE_SERVICE_ROLE_KEY || '');

function readBody(req) {
  let b = req.body;
  if (typeof b === 'string') {
    try { b = JSON.parse(b); } catch (e) { b = null; }
  }
  if (typeof b === 'string' && b.length) {
    try { b = JSON.parse(b); } catch (e) { b = null; }
  }
  if (!b || typeof b !== 'object' || Array.isArray(b)) return {};
  return b;
}

function json(res, status, obj) {
  res.statusCode = status;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.setHeader('Cache-Control', 'no-store');
  res.end(JSON.stringify(obj));
}

function str(v) {
  return typeof v === 'string' ? v : (v == null ? '' : String(v));
}

function bool(v) {
  return v === true;
}

async function rpc(name, args) {
  if (!SB || !KEY) {
    const e = new Error('missing_env');
    e.status = 500;
    throw e;
  }
  const r = await fetch(SB + '/rest/v1/rpc/' + name, {
    method: 'POST',
    headers: {
      apikey: KEY,
      Authorization: 'Bearer ' + KEY,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(args || {})
  });
  const text = await r.text();
  let data = null;
  try { data = text ? JSON.parse(text) : null; } catch (e) { data = null; }
  if (!r.ok) {
    const e = new Error('rpc_failed');
    e.status = r.status;
    e.detail = text.slice(0, 300);
    throw e;
  }
  return data;
}

/* REST DELETE — service_role 전용 (예: restDelete('sg_users', 'id=eq.<uuid>&select=id') → 삭제된 행 배열)
 * sg_users 행을 지우면 ON DELETE CASCADE 로 세션·독서기록·공유 모임/멤버십이 함께 정리된다. */
async function restDelete(table, query) {
  if (!SB || !KEY) {
    const e = new Error('missing_env');
    e.status = 500;
    throw e;
  }
  const r = await fetch(SB + '/rest/v1/' + table + (query ? '?' + query : ''), {
    method: 'DELETE',
    headers: {
      apikey: KEY,
      Authorization: 'Bearer ' + KEY,
      Accept: 'application/json',
      Prefer: 'return=representation'
    }
  });
  const text = await r.text();
  let data = null;
  try { data = text ? JSON.parse(text) : null; } catch (e) { data = null; }
  if (!r.ok) {
    const e = new Error('rest_failed');
    e.status = r.status;
    e.detail = text.slice(0, 300);
    throw e;
  }
  return Array.isArray(data) ? data : [];
}

/* 응답에 HTTP 상태 코드를 함께 지정할 때 (예: withStatus(403, { ok:false, code:'wrong_password' })) */
function withStatus(status, obj) {
  return Object.assign({}, obj, { __status: status });
}

/* 세션 토큰 꺼내기 — Authorization: Bearer <token> (GET /api/state) 또는 본문 token (POST) */
function bearer(req) {
  const h = req && req.headers ? (req.headers.authorization || req.headers.Authorization || '') : '';
  const m = /^Bearer\s+(.+)$/i.exec(String(h || '').trim());
  return m ? m[1].trim() : '';
}

function handle(fn, opts) {
  const methods = (opts && opts.methods) || ['POST'];
  return async function (req, res) {
    try {
      if (methods.indexOf(req.method) === -1) {
        res.setHeader('Allow', methods.join(', '));
        return json(res, 405, { ok: false, code: 'method_not_allowed' });
      }
      const body = readBody(req);
      const out = await fn(body, req);
      if (out && typeof out === 'object' && out.__status) {
        const status = Number(out.__status) || 200;
        const payload = Object.assign({}, out);
        delete payload.__status;
        return json(res, status, payload);
      }
      return json(res, 200, out);
    } catch (e) {
      const detail = e && e.detail ? e.detail : (e && e.message ? e.message : 'error');
      const status = e && e.status === 500 ? 500 : 502;
      return json(res, status, { ok: false, code: 'server_error', detail: String(detail).slice(0, 200) });
    }
  };
}

module.exports = {
  SB: SB, KEY: KEY,
  readBody: readBody, json: json, str: str, bool: bool, rpc: rpc,
  restDelete: restDelete, withStatus: withStatus,
  bearer: bearer, handle: handle
};
