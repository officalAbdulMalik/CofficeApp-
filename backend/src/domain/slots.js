// Pickup slots, INSTRUCTIONS.md §6.2 and §6.3.

export const SLOT_MS = 5 * 60 * 1000;
export const BUSY_EXTRA_MINUTES = 10;
/** Fastest promise for an empty bar. */
export const BASE_WAIT_MINUTES = 5;

export const slotStart = (instant) => Math.floor(Number(instant) / SLOT_MS) * SLOT_MS;

/** Minutes until a new ASAP order is ready, given the prep work already waiting. */
export function waitMinutes({ backlogSeconds, capacity, mode }) {
  const queue = Math.ceil((backlogSeconds / Math.max(1, capacity)) * 5);
  return BASE_WAIT_MINUTES + queue + (mode === 'busy' ? BUSY_EXTRA_MINUTES : 0);
}

/** Prep seconds already booked per slot start. */
export function slotLoads(orders) {
  const loads = new Map();
  for (const order of orders) {
    const key = slotStart(order.pickupAt);
    loads.set(key, (loads.get(key) ?? 0) + order.prepSeconds);
  }
  return loads;
}

export const isFull = (loads, start, capacity) => (loads.get(slotStart(start)) ?? 0) >= capacity;

/** ASAP pickup: `earliest`, or the start of the first slot after it with room. */
export function asapPickup({ earliest, loads, capacity }) {
  if (!isFull(loads, earliest, capacity)) return new Date(earliest);
  let start = slotStart(earliest) + SLOT_MS;
  while (isFull(loads, start, capacity)) start += SLOT_MS;
  return new Date(start);
}

/** Slots a customer can pick, from the first whole slot after `earliest` until closing. */
export function listSlots({ earliest, closesAt, loads, capacity, count = 12 }) {
  const slots = [];
  let start = slotStart(Number(earliest) - 1) + SLOT_MS;
  while (slots.length < count && start < Number(closesAt)) {
    slots.push({ start: new Date(start), full: isFull(loads, start, capacity) });
    start += SLOT_MS;
  }
  return slots;
}
