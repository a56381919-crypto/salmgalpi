/* 삶,갈피 독서 기록 — 서버 동기화
 * GET  /api/state  (Authorization: Bearer <token>)                → 최신 기록 불러오기
 * POST /api/state  { action:'save', token, data }                 → 기록 저장
 *                  { action:'merge', token, data }                → 기기 기록을 서버에 안전 병합(기존 우선, 중복 제거)
 *                  { action:'seed_merge', token }                 → 2027 독서모임 4개 모임 · 49회 일정 병합 (전미경 계정 전용, 다른 계정은 forbidden)
 * 모든 요청은 세션 토큰이 유효할 때만 처리됩니다. */
'use strict';

const L = require('./_lib.js');

module.exports = L.handle(async function (body, req) {
  const isGet = req.method === 'GET';
  const action = isGet ? 'get' : L.str(body.action || 'get');
  const token = (isGet ? L.bearer(req) : L.str(body.token)).slice(0, 200);
  if (!token) return { ok: false, code: 'unauthorized' };

  if (action === 'get' || action === 'load') {
    return await L.rpc('sg_state_get', { p_token: token });
  }
  if (action === 'save') {
    return await L.rpc('sg_state_save', { p_token: token, p_data: body.data == null ? null : body.data });
  }
  if (action === 'merge') {
    return await L.rpc('sg_state_merge', { p_token: token, p_data: body.data == null ? null : body.data });
  }
  if (action === 'seed_merge') {
    return await L.rpc('sg_state_merge_seed', { p_token: token });
  }
  return { ok: false, code: 'bad_action' };
}, { methods: ['GET', 'POST'] });
