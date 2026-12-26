// Staffing rules for the Staff screen and "To do today" (§6.8).

/** Orders one barista handles in an hour at the bar. */
export const ORDERS_PER_STAFF_HOUR = 25;

/** Staff needed for a forecast peak, never fewer than one. */
export function staffNeeded(forecastPeakPerHour) {
  return Math.max(1, Math.ceil(forecastPeakPerHour / ORDERS_PER_STAFF_HOUR));
}

/** A day has a gap when the forecast peak is above what scheduled staff can make. */
export function hasGap(forecastPeakPerHour, staffScheduled) {
  return forecastPeakPerHour > staffScheduled * ORDERS_PER_STAFF_HOUR;
}

/**
 * Splits a tip pool by hours worked. Integer minor units; the remainder
 * goes to the people with the largest fractional share so the total adds up.
 * @param {number} pool
 * @param {{name: string, hours: number}[]} people
 */
export function splitTips(pool, people) {
  const totalHours = people.reduce((sum, p) => sum + p.hours, 0);
  if (totalHours === 0) return people.map((p) => ({ ...p, amount: 0 }));
  const shares = people.map((p, i) => {
    const exact = (pool * p.hours) / totalHours;
    return { ...p, index: i, amount: Math.floor(exact), rest: exact % 1 };
  });
  let left = pool - shares.reduce((sum, s) => sum + s.amount, 0);
  for (const share of [...shares].sort((a, b) => b.rest - a.rest)) {
    if (left === 0) break;
    share.amount += 1;
    left -= 1;
  }
  return shares.map(({ index: _i, rest: _r, ...p }) => p);
}
