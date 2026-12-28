// Branch-local dates. The database stores UTC; days, opening hours and shifts
// follow the branch's own timezone.

const WEEKDAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const formatters = new Map();

function formatter(timeZone) {
  if (!formatters.has(timeZone)) {
    formatters.set(
      timeZone,
      new Intl.DateTimeFormat('en-GB', {
        timeZone, hourCycle: 'h23', weekday: 'short',
        year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', second: '2-digit',
      }),
    );
  }
  return formatters.get(timeZone);
}

/** Wall-clock parts of an instant in a timezone. `weekday` is 0 for Monday. */
export function zoned(instant, timeZone) {
  const p = Object.fromEntries(formatter(timeZone).formatToParts(instant).map((x) => [x.type, x.value]));
  return {
    date: `${p.year}-${p.month}-${p.day}`,
    time: `${p.hour}:${p.minute}`,
    hour: Number(p.hour),
    minute: Number(p.minute),
    second: Number(p.second),
    weekday: WEEKDAYS.indexOf(p.weekday),
  };
}

/** The instant when a timezone's wall clock shows `date` `time`. */
export function toInstant(date, time, timeZone) {
  const asUtc = Date.parse(`${date}T${time.slice(0, 5)}:00Z`);
  let guess = asUtc;
  // Two passes settle the offset across daylight-saving changes.
  for (let i = 0; i < 2; i++) {
    const z = zoned(new Date(guess), timeZone);
    const shown = Date.parse(`${z.date}T${z.time}:00Z`);
    guess += asUtc - shown;
  }
  return new Date(guess);
}

export function addDays(date, days) {
  return new Date(Date.parse(`${date}T00:00:00Z`) + days * 86400000).toISOString().slice(0, 10);
}

export function weekdayOf(date) {
  return (new Date(`${date}T00:00:00Z`).getUTCDay() + 6) % 7;
}

/** Monday of the week that holds `date`. */
export function weekStart(date) {
  return addDays(date, -weekdayOf(date));
}

/** Start and end instants of a local day. */
export function dayBounds(date, timeZone) {
  return { from: toInstant(date, '00:00', timeZone), to: toInstant(addDays(date, 1), '00:00', timeZone) };
}

/**
 * The opening window that holds `now`, or null when closed. A closing time at
 * or before the opening time means the next morning.
 * @param {({open: string, close: string} | null)[]} hours Monday first
 */
export function openWindow(hours, now, timeZone) {
  const today = zoned(now, timeZone).date;
  for (const date of [today, addDays(today, -1)]) {
    const h = hours[weekdayOf(date)];
    if (!h) continue;
    const from = toInstant(date, h.open, timeZone);
    const to = toInstant(h.close <= h.open ? addDays(date, 1) : date, h.close, timeZone);
    if (now >= from && now < to) return { from, to };
  }
  return null;
}

/** Hours a branch is open on a weekday, for "runs out" estimates. */
export function openHours(h) {
  if (!h) return 0;
  const minutes = (t) => Number(t.slice(0, 2)) * 60 + Number(t.slice(3, 5));
  const span = minutes(h.close) - minutes(h.open);
  return (span <= 0 ? span + 1440 : span) / 60;
}

/** Groups equal days for display: [{days: 'Mon–Fri', time: '07:00 – 21:00'}, …]. */
export function hoursSummary(hours) {
  const groups = [];
  hours.forEach((h, i) => {
    const time = h ? `${h.open} – ${h.close}` : 'Closed';
    const last = groups.at(-1);
    if (last?.time === time) last.to = i;
    else groups.push({ from: i, to: i, time });
  });
  return groups.map((g) => ({ days: g.from === g.to ? WEEKDAYS[g.from] : `${WEEKDAYS[g.from]}–${WEEKDAYS[g.to]}`, time: g.time }));
}

export { WEEKDAYS };
