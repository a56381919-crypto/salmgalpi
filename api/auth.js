/* 삶,갈피 계정 — 회원가입·로그인·로그아웃·세션 확인·비밀번호 변경·회원 탈퇴
 * 비밀번호는 Postgres(pgcrypto bcrypt)에서만 해시하고, 세션 토큰은 SHA-256 해시로만 저장합니다. */
'use strict';

const L = require('./_lib.js');

module.exports = L.handle(async function (body) {
  const action = L.str(body.action);
  const username = L.str(body.username).slice(0, 60);
  const password = L.str(body.password).slice(0, 200);
  const token = L.str(body.token).slice(0, 200);

  if (action === 'signup') {
    if (!username || !password) return { ok: false, code: 'bad_request' };
    return await L.rpc('sg_auth_signup', { p_username: username, p_password: password });
  }
  if (action === 'login') {
    if (!username || !password) return { ok: false, code: 'bad_request' };
    return await L.rpc('sg_auth_login', { p_username: username, p_password: password });
  }
  if (action === 'logout') {
    if (token) await L.rpc('sg_auth_logout', { p_token: token });
    return { ok: true };
  }
  if (action === 'me') {
    if (!token) return { ok: false, code: 'unauthorized' };
    return await L.rpc('sg_auth_me', { p_token: token });
  }
  if (action === 'deleteAccount' || action === 'delete_account') {
    // 로그인 토큰으로 본인을 확인하고 현재 비밀번호를 다시 검증한 뒤 내 계정만 삭제한다.
    // sg_users 행 삭제 → sg_sessions · sg_user_state · sg_shared_clubs · sg_shared_club_members 는
    // ON DELETE CASCADE 로 함께 정리된다(멤버가 각자 책장에 가져간 사본은 멤버의 기록이므로 유지).
    // 응답에는 비밀번호·토큰·내부 DB 정보를 담지 않는다.
    if (!token) return L.withStatus(401, { ok: false, code: 'unauthorized' });
    if (!password) return L.withStatus(400, { ok: false, code: 'password_required' });
    let me = null;
    try { me = await L.rpc('sg_auth_me', { p_token: token }); } catch (e) { me = null; }
    if (!me || !me.ok || !me.user_id) return L.withStatus(401, { ok: false, code: 'unauthorized' });
    let verify = null;
    try { verify = await L.rpc('sg_auth_login', { p_username: L.str(me.username), p_password: password }); } catch (e) { verify = null; }
    if (!verify || !verify.ok) {
      if (verify && verify.code === 'invalid_credentials') return L.withStatus(403, { ok: false, code: 'wrong_password' });
      return L.withStatus(500, { ok: false, code: 'server_error' });
    }
    const verifyToken = L.str(verify.token);
    let deleted = false;
    try {
      const rows = await L.restDelete('sg_users', 'id=eq.' + encodeURIComponent(L.str(me.user_id)) + '&select=id');
      deleted = rows.length >= 1;
    } catch (e) { deleted = false; }
    if (deleted) return { ok: true };
    // 삭제되지 않았으면 방금 비밀번호 확인용으로 만든 세션을 정리한다.
    if (verifyToken) { try { await L.rpc('sg_auth_logout', { p_token: verifyToken }); } catch (e) {} }
    return L.withStatus(500, { ok: false, code: 'server_error' });
  }
  if (action === 'changePassword' || action === 'change_password') {
    const oldPassword = L.str(body.oldPassword).slice(0, 200);
    const newPassword = L.str(body.newPassword).slice(0, 200);
    if (!token) return { ok: false, code: 'unauthorized' };
    if (!oldPassword || !newPassword) return { ok: false, code: 'bad_password' };
    return await L.rpc('sg_change_password', { p_token: token, p_old: oldPassword, p_new: newPassword });
  }
  return { ok: false, code: 'bad_action' };
});
