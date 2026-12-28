// Stock rules from INSTRUCTIONS.md §6.5 and §6.8.

/** Hours left at today's pace. Infinity when nothing is used. */
export function hoursLeft(onHand, usesPerDay, openHoursPerDay) {
  if (usesPerDay <= 0) return Infinity;
  return onHand / (usesPerDay / openHoursPerDay);
}

/**
 * Status shown in the Stock table.
 * - `out`: nothing on hand.
 * - `low`: runs out in under 3 hours (goes on "To do today").
 * - `reorder`: below par level.
 * - `ok`: otherwise.
 */
export function stockStatus({ onHand, parLevel, usesPerDay }, openHoursPerDay) {
  if (onHand <= 0) return 'out';
  if (hoursLeft(onHand, usesPerDay, openHoursPerDay) < 3) return 'low';
  if (onHand < parLevel) return 'reorder';
  return 'ok';
}

/** Order enough to get back to par plus one day of use. */
export function reorderQty({ onHand, parLevel, usesPerDay }) {
  return Math.max(0, Math.ceil(parLevel + usesPerDay - onHand));
}

/**
 * Suggested reorder lines grouped by supplier, only for items that need it.
 * @returns {{supplier: object, lines: {ingredient: object, qty: number}[]}[]}
 */
export function suggestedReorder(levels, suppliers, openHoursPerDay) {
  const groups = new Map();
  for (const level of levels) {
    if (stockStatus(level, openHoursPerDay) === 'ok') continue;
    const qty = reorderQty(level);
    if (qty === 0) continue;
    const supplierId = level.ingredient.supplierId;
    if (!groups.has(supplierId)) {
      groups.set(supplierId, { supplier: suppliers.get(supplierId), lines: [] });
    }
    groups.get(supplierId).lines.push({ ingredient: level.ingredient, qty });
  }
  return [...groups.values()];
}

/** Human "runs out" label: "2 h", "3 days", "—". */
export function runsOutLabel(hours, openHoursPerDay) {
  if (!Number.isFinite(hours)) return '—';
  if (hours < openHoursPerDay) return `${Math.max(1, Math.floor(hours))} h`;
  const days = Math.round(hours / openHoursPerDay);
  return days === 1 ? '1 day' : `${days} days`;
}

/** WhatsApp click-to-chat link with the order text. */
export function whatsAppOrderLink(phone, branchName, lines) {
  const body = [
    `Order for ${branchName}:`,
    ...lines.map((l) => `• ${l.ingredient.name}: ${l.qty} ${l.ingredient.unit}`),
  ].join('\n');
  return `https://wa.me/${phone.replace(/\D/g, '')}?text=${encodeURIComponent(body)}`;
}
