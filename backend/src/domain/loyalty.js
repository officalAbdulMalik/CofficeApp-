// Stamps, INSTRUCTIONS.md §6.7.

export const STAMP_GOAL = 10;
export const REFERRAL_STAMPS = 2;
export const BIRTHDAY_WINDOW_DAYS = 7;

/** +1 per drink; a drink paid with a reward earns nothing. */
export function stampsEarned(lines, usedReward) {
  const drinks = lines.filter((l) => l.isDrink).reduce((sum, l) => sum + l.qty, 0);
  return Math.max(0, drinks - (usedReward ? 1 : 0));
}

/** How many free drinks a balance unlocks, and what stays on the card. */
export function redeemable(balance) {
  const rewards = Math.max(0, Math.floor(balance / STAMP_GOAL));
  return { rewards, left: balance - rewards * STAMP_GOAL };
}

/** Next date (YYYY-MM-DD) of a birthday on or after `from`; 29 Feb falls on 28 Feb in short years. */
export function nextBirthday(birthday, from) {
  const [, month, day] = birthday.split('-');
  for (const year of [Number(from.slice(0, 4)), Number(from.slice(0, 4)) + 1]) {
    const isLeap = new Date(Date.UTC(year, 1, 29)).getUTCMonth() === 1;
    const date = `${year}-${month}-${month === '02' && day === '29' && !isLeap ? '28' : day}`;
    if (date >= from) return date;
  }
  return null;
}
