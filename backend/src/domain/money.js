// Money is always integer minor units (ADR-012). Text only at the edge.

/**
 * Formats integer minor units in the café's currency, e.g. 480 PKR → "Rs 480", 480 USD → "$4.80".
 * @param {number} minor
 * @param {string} currency ISO 4217 code
 */
export function formatMoney(minor, currency) {
  const format = new Intl.NumberFormat('en', {
    style: 'currency',
    currency,
    currencyDisplay: 'narrowSymbol',
  });
  return format.format(minor / 10 ** currencyDigits(currency));
}

/** Decimals a currency shows: 2 for USD, 0 for PKR. */
export function currencyDigits(currency) {
  return new Intl.NumberFormat('en', { style: 'currency', currency }).resolvedOptions().maximumFractionDigits ?? 2;
}

/** Basis points → percent: 7000 → "70%", 6979 → "69.8%". */
export function formatPercentBp(bp) {
  const tenths = Math.round(bp / 10) / 10;
  return `${Number.isInteger(tenths) ? tenths : tenths.toFixed(1)}%`;
}

/** Signed change between two amounts in basis points, e.g. +1250 = +12.5 %. */
export function changeBp(current, previous) {
  if (previous === 0) return 0;
  return Math.round(((current - previous) / previous) * 10000);
}
