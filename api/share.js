/* 삶,갈피 모임 초대 코드 공유 — Vercel 서버리스 함수 (service_role 전용, 세션 토큰 필요)
 * GET  /api/share  (Authorization: Bearer <token>)                 → 내가 방장인 공유 모임 + 참여 중인 공유 모임
 * POST /api/share  { action:'list'|'preview'|'enable'|'refresh'|'disable'|'join'|'leave'|'pull', token, ... }
 *   preview  { code }            초대 코드 미리보기 (꺼진 코드·없는 코드는 not_found)
 *   enable   { clubId }          방장: 공유 켜기 · 새 6자리 코드 발급
 *   refresh  { clubId }          방장: 코드 재발급 (이전 코드 무효화)
 *   disable  { clubId }          방장: 공유 끄기
 *   join     { code }            참여자: 모임에 참여 (내 기록에 모임·도서 안전 병합)
 *   leave    { shareId }         참여자: 모임 나가기 (공유 멤버십만 해제 · 개인 기록 유지)
 *   pull     { shareId }         참여자: 방장이 바꾼 최신 일정·도서 반영
 * 공유 목록·스냅샷·진행 상태에는 방장·멤버의 개인 메모·감상·다른 책장이 담기지 않습니다. */
'use strict';

const L = require('./_lib.js');

module.exports = L.handle(async function (body, req) {
  const isGet = req.method === 'GET';
  const action = isGet ? 'list' : L.str(body.action || 'list');
  const token = (isGet ? L.bearer(req) : (L.str(body.token) || L.bearer(req))).slice(0, 200);
  if (!token) return { ok: false, code: 'unauthorized' };

  if (action === 'list') return await L.rpc('sg_share_list', { p_token: token });
  if (action === 'preview') return await L.rpc('sg_share_preview', { p_token: token, p_code: L.str(body.code).slice(0, 24) });
  if (action === 'enable') return await L.rpc('sg_share_enable', { p_token: token, p_club_id: L.str(body.clubId).slice(0, 80) });
  if (action === 'refresh') return await L.rpc('sg_share_refresh_code', { p_token: token, p_club_id: L.str(body.clubId).slice(0, 80) });
  if (action === 'disable') return await L.rpc('sg_share_disable', { p_token: token, p_club_id: L.str(body.clubId).slice(0, 80) });
  if (action === 'join') return await L.rpc('sg_share_join', { p_token: token, p_code: L.str(body.code).slice(0, 24) });
  if (action === 'leave') return await L.rpc('sg_share_leave', { p_token: token, p_share_id: L.str(body.shareId).slice(0, 80) });
  if (action === 'pull') return await L.rpc('sg_share_pull', { p_token: token, p_share_id: L.str(body.shareId).slice(0, 80) });
  return { ok: false, code: 'bad_action' };
}, { methods: ['GET', 'POST'] });
