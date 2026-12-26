import { createHash, randomBytes, randomInt, scryptSync, timingSafeEqual } from 'node:crypto';

/** Passwords and PINs: salted scrypt. */
export function hashSecret(secret) {
  const salt = randomBytes(16);
  return `${salt.toString('hex')}:${scryptSync(String(secret), salt, 32).toString('hex')}`;
}

export function verifySecret(secret, stored) {
  if (!stored) return false;
  const [salt, hash] = stored.split(':');
  const actual = scryptSync(String(secret), Buffer.from(salt, 'hex'), 32);
  return timingSafeEqual(actual, Buffer.from(hash, 'hex'));
}

export const sha256 = (text) => createHash('sha256').update(text).digest('hex');
export const randomToken = (bytes = 32) => randomBytes(bytes).toString('base64url');
export const randomHex = (bytes = 16) => randomBytes(bytes).toString('hex');
export const randomCode = () => String(randomInt(0, 10000)).padStart(4, '0');

/** Short invite code without look-alike characters. */
export function inviteCode() {
  const letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  return Array.from({ length: 6 }, () => letters[randomInt(letters.length)]).join('');
}
