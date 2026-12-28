import { AppError, forbidden, invalid, unauthenticated } from '../errors.js';
import { hashSecret, inviteCode, randomCode, randomToken, sha256, verifySecret } from '../domain/crypto.js';

const OTP_MINUTES = 10;
const OTP_PER_HOUR = 5;
const FAILURES_ALLOWED = 5;
const FAILURE_WINDOW_MS = 15 * 60 * 1000;
const API_DAYS = 180;
const PANEL_DAYS = 14;

export const isStaffRole = (role) => ['staff', 'manager', 'owner'].includes(role);

/**
 * Phone in E.164 form, or null. National numbers get the café's country code:
 * "0300 1234567" and "300 1234567" both become "+923001234567".
 */
export function normalizePhone(raw, countryCode) {
  const text = String(raw ?? '').trim();
  let digits = text.replace(/\D/g, '');
  if (text.startsWith('+')) return digits.length >= 8 && digits.length <= 15 ? `+${digits}` : null;
  if (digits.startsWith('00')) return normalizePhone(`+${digits.slice(2)}`, countryCode);
  const country = countryCode.replace(/\D/g, '');
  if (digits.startsWith(country) && digits.length > 10) digits = digits.slice(country.length);
  digits = digits.replace(/^0/, '');
  return digits.length >= 7 && digits.length <= 11 ? `+${country}${digits}` : null;
}

/** Slows down guessing: five wrong tries lock a phone, email or tablet for 15 minutes. */
export async function assertNotLocked(ctx, subject) {
  const row = await ctx.db.one('SELECT COUNT(*) AS n FROM auth_failures WHERE subject = ? AND created_at > ?', [
    subject, new Date(ctx.now().getTime() - FAILURE_WINDOW_MS),
  ]);
  if (row.n >= FAILURES_ALLOWED) throw new AppError(429, 'RATE_LIMITED', 'Too many wrong tries. Wait 15 minutes and try again.');
}

export const recordFailure = (ctx, subject) =>
  ctx.db.run('INSERT INTO auth_failures (subject, created_at) VALUES (?, ?)', [subject, ctx.now()]);

export async function issueToken(ctx, userId, kind) {
  const token = randomToken();
  const days = kind === 'panel' ? PANEL_DAYS : API_DAYS;
  await ctx.db.run('INSERT INTO auth_tokens (user_id, token_hash, kind, created_at, expires_at) VALUES (?, ?, ?, ?, ?)', [
    userId, sha256(token), kind, ctx.now(), new Date(ctx.now().getTime() + days * 86400000),
  ]);
  return token;
}

/** The user behind a token, or null. */
export async function userForToken(ctx, token, kind) {
  if (!token) return null;
  const row = await ctx.db.one(
    `SELECT u.* FROM auth_tokens t JOIN users u ON u.id = t.user_id
     WHERE t.token_hash = ? AND t.kind = ? AND t.expires_at > ? AND u.deleted_at IS NULL`,
    [sha256(token), kind, ctx.now()],
  );
  return row && { ...row, branchId: row.branch_id };
}

export const revokeToken = (ctx, token) => ctx.db.run('DELETE FROM auth_tokens WHERE token_hash = ?', [sha256(token)]);

export async function requestCode(ctx, rawPhone) {
  const phone = normalizePhone(rawPhone, ctx.config.countryCode);
  if (!phone) throw invalid('Enter a valid phone number', { phone: ['Not a phone number'] });
  await assertNotLocked(ctx, phone);
  const user = await ctx.db.one('SELECT role FROM users WHERE phone = ? AND deleted_at IS NULL', [phone]);
  // Staff sign in with their PIN, so no message is sent. The answer looks the same either way.
  if (user && isStaffRole(user.role)) return;
  const recent = await ctx.db.one('SELECT COUNT(*) AS n FROM otp_codes WHERE phone = ? AND created_at > ?', [phone, new Date(ctx.now().getTime() - 3600000)]);
  if (recent.n >= OTP_PER_HOUR) throw new AppError(429, 'RATE_LIMITED', 'Too many codes requested. Try again in an hour.');
  const code = ctx.otpSender.fixedCode ?? randomCode();
  await ctx.db.run('INSERT INTO otp_codes (phone, code_hash, created_at, expires_at) VALUES (?, ?, ?, ?)', [
    phone, sha256(`${phone}:${code}`), ctx.now(), new Date(ctx.now().getTime() + OTP_MINUTES * 60000),
  ]);
  await ctx.otpSender.send(phone, code);
}

/** Checks the code (or a staff PIN) and signs in, creating the customer on first use. */
export async function verifyCode(ctx, rawPhone, rawCode) {
  const phone = normalizePhone(rawPhone, ctx.config.countryCode);
  const code = String(rawCode ?? '').trim();
  if (!phone) throw invalid('Enter a valid phone number', { phone: ['Not a phone number'] });
  await assertNotLocked(ctx, phone);
  let user = await ctx.db.one('SELECT * FROM users WHERE phone = ? AND deleted_at IS NULL', [phone]);

  if (user && isStaffRole(user.role)) {
    if (!verifySecret(code, user.pin_hash)) return rejectCode(ctx, phone);
  } else {
    // Only the newest code works, and only once.
    const otp = await ctx.db.one('SELECT * FROM otp_codes WHERE phone = ? ORDER BY id DESC LIMIT 1', [phone]);
    if (!otp || otp.used_at || otp.expires_at <= ctx.now() || otp.code_hash !== sha256(`${phone}:${code}`)) return rejectCode(ctx, phone);
    const claimed = await ctx.db.run('UPDATE otp_codes SET used_at = ? WHERE id = ? AND used_at IS NULL', [ctx.now(), otp.id]);
    if (claimed.affectedRows === 0) return rejectCode(ctx, phone);
    if (!user) user = await createCustomer(ctx, phone);
  }
  await ctx.db.run('DELETE FROM auth_failures WHERE subject = ?', [phone]);
  return { token: await issueToken(ctx, user.id, 'api'), user, isNew: user.role === 'customer' && user.name === '' };
}

async function rejectCode(ctx, phone) {
  await recordFailure(ctx, phone);
  throw invalid('That code isn’t right', { code: ['Wrong or expired code'] });
}

async function createCustomer(ctx, phone) {
  await ctx.db.run('INSERT IGNORE INTO users (role, phone, referral_code, created_at) VALUES (?, ?, ?, ?)', ['customer', phone, inviteCode(), ctx.now()]);
  return ctx.db.one('SELECT * FROM users WHERE phone = ?', [phone]);
}

/** Owner panel sign-in with email and password (ADR-011). */
export async function panelSignIn(ctx, rawEmail, password) {
  const email = String(rawEmail ?? '').trim().toLowerCase();
  await assertNotLocked(ctx, email);
  const user = await ctx.db.one('SELECT * FROM users WHERE email = ? AND deleted_at IS NULL', [email]);
  // Hash even for unknown emails so the answer takes the same time.
  const isRight = verifySecret(password ?? '', user?.password_hash ?? DUMMY_HASH);
  if (!user || !isRight || !user.password_hash) {
    await recordFailure(ctx, email);
    throw unauthenticated('That email and password don’t match');
  }
  if (!['owner', 'manager'].includes(user.role)) throw forbidden('Only owners and managers can use this panel');
  await ctx.db.run('DELETE FROM auth_failures WHERE subject = ?', [email]);
  return issueToken(ctx, user.id, 'panel');
}

const DUMMY_HASH = hashSecret('no-such-user');

export async function changePassword(ctx, user, current, next, keepToken) {
  if (!verifySecret(current ?? '', user.password_hash)) throw invalid('Your current password isn’t right');
  if (String(next ?? '').length < 8) throw invalid('Use at least 8 characters for the new password');
  await ctx.db.run('UPDATE users SET password_hash = ? WHERE id = ?', [hashSecret(next), user.id]);
  await ctx.db.run('DELETE FROM auth_tokens WHERE user_id = ? AND token_hash <> ?', [user.id, sha256(keepToken)]);
}
