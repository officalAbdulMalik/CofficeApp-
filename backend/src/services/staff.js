import { AppError, invalid, notFound, forbidden } from '../errors.js';
import { hashSecret, verifySecret } from '../domain/crypto.js';
import { addDays, dayBounds, weekStart, weekdayOf, WEEKDAYS, zoned } from '../domain/time.js';
import { hasGap, splitTips, staffNeeded } from '../domain/staffing.js';
import { assertNotLocked, normalizePhone, recordFailure } from './auth.js';

const ROLES = { staff: 'Barista', manager: 'Manager', owner: 'Owner' };

export const branchStaff = (db, branchId) =>
  db.all("SELECT * FROM users WHERE branch_id = ? AND role IN ('staff','manager') AND deleted_at IS NULL ORDER BY role = 'manager' DESC, name", [branchId]);

/** Whoever has this PIN at the branch, or null. */
async function findByPin(db, branchId, pin) {
  return (await branchStaff(db, branchId)).find((u) => verifySecret(pin ?? '', u.pin_hash)) ?? null;
}

export async function verifyManagerPin(ctx, branchId, pin) {
  const subject = `manager-pin:${branchId}`;
  await assertNotLocked(ctx, subject);
  const person = await findByPin(ctx.db, branchId, pin);
  if (person?.role === 'manager') return person;
  if (pin) await recordFailure(ctx, subject);
  throw new AppError(403, 'MANAGER_PIN_REQUIRED', pin ? 'That isn’t a manager’s PIN' : 'A manager’s PIN is needed for a refund');
}

/** Clock in or out with a staff PIN on the branch tablet (§9). */
export async function clock(ctx, branchId, { type, pin }) {
  if (!['in', 'out'].includes(type)) throw invalid('Pick clock in or clock out', { type: ['Unknown'] });
  const subject = `clock:${branchId}`;
  await assertNotLocked(ctx, subject);
  const person = await findByPin(ctx.db, branchId, pin);
  if (!person) {
    await recordFailure(ctx, subject);
    throw invalid('No one here has that PIN', { pin: ['Unknown PIN'] });
  }
  const last = await ctx.db.one('SELECT * FROM clock_events WHERE user_id = ? ORDER BY id DESC LIMIT 1', [person.id]);
  if ((last?.type ?? 'out') === type) throw new AppError(409, 'ALREADY_CLOCKED', `${person.name} is already clocked ${type}`);
  const at = ctx.now();
  await ctx.db.run('INSERT INTO clock_events (user_id, branch_id, type, at) VALUES (?, ?, ?, ?)', [person.id, branchId, type, at]);
  return { name: person.name, type, at };
}

/** Hours worked per person between two instants, counting an open shift up to now. */
async function hoursWorked(ctx, branchId, from, to) {
  const events = await ctx.db.all('SELECT * FROM clock_events WHERE branch_id = ? AND at >= ? AND at < ? ORDER BY user_id, at, id', [branchId, from, to]);
  const totals = new Map();
  const openAt = new Map();
  for (const e of events) {
    if (e.type === 'in') openAt.set(e.user_id, e.at);
    else if (openAt.has(e.user_id)) {
      totals.set(e.user_id, (totals.get(e.user_id) ?? 0) + (e.at - openAt.get(e.user_id)));
      openAt.delete(e.user_id);
    }
  }
  const end = Math.min(ctx.now(), to);
  // A forgotten clock-out counts for 12 hours at most.
  for (const [id, at] of openAt) totals.set(id, (totals.get(id) ?? 0) + Math.min(Math.max(0, end - at), 12 * 3600000));
  return new Map([...totals].map(([id, ms]) => [id, Math.round((ms / 3600000) * 10) / 10]));
}

/** Busiest hour expected on each weekday: the average peak of the last four weeks. */
async function forecastPeaks(ctx, branch, monday) {
  const from = dayBounds(addDays(monday, -28), branch.timezone).from;
  const to = dayBounds(monday, branch.timezone).from;
  const rows = await ctx.db.all("SELECT created_at FROM orders WHERE branch_id = ? AND status <> 'cancelled' AND created_at >= ? AND created_at < ?", [branch.id, from, to]);
  const perHour = new Map();
  for (const r of rows) {
    const z = zoned(r.created_at, branch.timezone);
    const key = `${z.date}|${z.hour}`;
    perHour.set(key, (perHour.get(key) ?? 0) + 1);
  }
  const peaks = new Map();
  for (const [key, n] of perHour) {
    const date = key.split('|')[0];
    peaks.set(date, Math.max(peaks.get(date) ?? 0, n));
  }
  return WEEKDAYS.map((_, i) => {
    const days = [...peaks].filter(([date]) => weekdayOf(date) === i).map(([, n]) => n);
    return days.length ? Math.round(days.reduce((a, b) => a + b, 0) / days.length) : 0;
  });
}

const minutes = (t) => Number(t.slice(0, 2)) * 60 + Number(t.slice(3, 5));

export async function staffView(ctx, branch, week) {
  const today = zoned(ctx.now(), branch.timezone).date;
  const monday = weekStart(/^\d{4}-\d\d-\d\d$/.test(week ?? '') && !Number.isNaN(Date.parse(week)) ? week : today);
  const dates = WEEKDAYS.map((_, i) => addDays(monday, i));
  const people = await branchStaff(ctx.db, branch.id);
  const shifts = await ctx.db.all('SELECT * FROM shifts WHERE branch_id = ? AND work_date BETWEEN ? AND ?', [branch.id, dates[0], dates[6]]);
  const forecast = await forecastPeaks(ctx, branch, monday);
  const find = (userId, date) => shifts.find((s) => s.user_id === userId && s.work_date === date) ?? null;

  const days = dates.map((date, i) => {
    const on = people.map((p) => find(p.id, date)).filter(Boolean);
    // Most people on at the same time, checked at each shift start.
    const peakCover = Math.max(0, ...on.map((s) => on.filter((o) => minutes(o.starts) <= minutes(s.starts) && endOf(o) > minutes(s.starts)).length));
    const isOpenDay = Boolean(branch.hours[i]);
    return {
      day: WEEKDAYS[i], date, isToday: date === today, forecast: forecast[i],
      needed: isOpenDay ? staffNeeded(forecast[i]) : 0, peakCover,
      gap: isOpenDay && date >= today && (hasGap(forecast[i], peakCover) || peakCover === 0),
    };
  });

  const { from, to } = { from: dayBounds(dates[0], branch.timezone).from, to: dayBounds(addDays(dates[6], 1), branch.timezone).from };
  const hours = await hoursWorked(ctx, branch.id, from, to);
  const pool = Number((await ctx.db.one(
    "SELECT COALESCE(SUM(o.tip), 0) AS n FROM orders o JOIN payments p ON p.order_id = o.id WHERE o.branch_id = ? AND o.status <> 'cancelled' AND p.status = 'paid' AND p.paid_at >= ? AND p.paid_at < ?",
    [branch.id, from, to],
  )).n);

  const todayFrom = dayBounds(today, branch.timezone).from;
  const latest = new Map();
  for (const e of await ctx.db.all('SELECT * FROM clock_events WHERE branch_id = ? AND at >= ? ORDER BY id', [branch.id, todayFrom])) latest.set(e.user_id, e);
  const nowTime = zoned(ctx.now(), branch.timezone).time;

  const tasks = await ctx.db.all('SELECT * FROM training_tasks ORDER BY id');
  const done = await ctx.db.all('SELECT * FROM training_done');
  return {
    monday, prevWeek: addDays(monday, -7), nextWeek: addDays(monday, 7), days,
    unpublished: shifts.filter((s) => !s.is_published).length,
    people: people.map((p) => {
      const e = latest.get(p.id);
      const shift = find(p.id, today);
      const status = e?.type === 'in' ? 'in' : e?.type === 'out' ? 'done' : !shift ? 'off' : shift.starts.slice(0, 5) < nowTime ? 'late' : 'due';
      return {
        id: p.id, name: p.name, role: ROLES[p.role], status,
        at: e ? zoned(e.at, branch.timezone).time : shift?.starts.slice(0, 5) ?? null,
        shifts: dates.map((d) => find(p.id, d)).map((s) => s && { starts: s.starts.slice(0, 5), ends: s.ends.slice(0, 5), isPublished: Boolean(s.is_published) }),
      };
    }),
    tips: { pool, split: splitTips(pool, people.map((p) => ({ name: p.name, hours: hours.get(p.id) ?? 0 }))) },
    training: tasks.map((t) => ({
      id: t.id, name: t.name, total: people.length,
      done: people.map((p) => ({ id: p.id, name: p.name, isDone: done.some((d) => d.task_id === t.id && d.user_id === p.id) })),
    })),
  };
}

const endOf = (s) => (minutes(s.ends) <= minutes(s.starts) ? minutes(s.ends) + 1440 : minutes(s.ends));

export async function saveShift(ctx, branch, { userId, date, starts, ends }) {
  const person = (await branchStaff(ctx.db, branch.id)).find((p) => p.id === Number(userId));
  if (!person) throw notFound('That person doesn’t work at this branch');
  if (!/^\d{4}-\d\d-\d\d$/.test(date ?? '')) throw invalid('Pick a day');
  if (!starts && !ends) {
    await ctx.db.run('DELETE FROM shifts WHERE branch_id = ? AND user_id = ? AND work_date = ?', [branch.id, person.id, date]);
    return;
  }
  if (!isTime(starts) || !isTime(ends)) throw invalid('Enter a start and an end time');
  if (starts === ends) throw invalid('A shift can’t start and end at the same time');
  if (endOf({ starts, ends }) - minutes(starts) > 16 * 60) throw invalid('That shift is longer than 16 hours. Check the times.');
  await ctx.db.run(
    `INSERT INTO shifts (branch_id, user_id, work_date, starts, ends) VALUES (?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE starts = VALUES(starts), ends = VALUES(ends), is_published = 0`,
    [branch.id, person.id, date, starts, ends],
  );
}

export const isTime = (t) => /^([01]\d|2[0-3]):[0-5]\d$/.test(t ?? '');

export async function publishShifts(ctx, branch, monday) {
  await ctx.db.run('UPDATE shifts SET is_published = 1 WHERE branch_id = ? AND work_date BETWEEN ? AND ?', [branch.id, monday, addDays(monday, 6)]);
  ctx.realtime.publish(`branch:${branch.id}`, 'shifts');
}

/** A person's published shifts that haven't ended yet, for the staff app. */
export async function myShifts(ctx, user) {
  const branch = await ctx.db.one('SELECT timezone FROM branches WHERE id = ?', [user.branch_id]);
  if (!branch) return [];
  const { date: today, time } = zoned(ctx.now(), branch.timezone);
  const rows = await ctx.db.all('SELECT * FROM shifts WHERE user_id = ? AND is_published = 1 AND work_date BETWEEN ? AND ? ORDER BY work_date', [user.id, today, addDays(today, 13)]);
  const isOver = (s) => s.work_date === today && s.ends.slice(0, 5) <= time;
  return rows.filter((s) => !isOver(s)).map((s) => ({ date: s.work_date, starts: s.starts.slice(0, 5), ends: s.ends.slice(0, 5) }));
}

export async function setTraining(ctx, taskId, userId, isDone) {
  if (isDone) await ctx.db.run('INSERT IGNORE INTO training_done (task_id, user_id) VALUES (?, ?)', [taskId, userId]);
  else await ctx.db.run('DELETE FROM training_done WHERE task_id = ? AND user_id = ?', [taskId, userId]);
}

/** Creates or updates a staff, manager or owner account. */
export async function saveStaffAccount(ctx, actor, id, input) {
  const role = input.role;
  const name = String(input.name ?? '').trim().slice(0, 80);
  if (!ROLES[role]) throw invalid('Pick a role');
  if (!name) throw invalid('Enter a name');
  const phone = input.phone ? normalizePhone(input.phone, ctx.config.countryCode) : null;
  if (input.phone && !phone) throw invalid('Enter a valid phone number');
  const email = String(input.email ?? '').trim().toLowerCase() || null;
  if (email && !/^\S+@\S+\.\S+$/.test(email)) throw invalid('Enter a valid email');
  const branchId = role === 'owner' ? Number(input.branch_id) || null : Number(input.branch_id);
  if (role !== 'owner' && !(await ctx.db.one('SELECT id FROM branches WHERE id = ?', [branchId || 0]))) throw invalid('Pick a branch');

  const existing = id ? await ctx.db.one("SELECT * FROM users WHERE id = ? AND role <> 'customer' AND deleted_at IS NULL", [id]) : null;
  if (id && !existing) throw notFound('Account not found');
  if (existing?.id === actor.id && role !== 'owner') throw forbidden('You can’t remove your own owner access');
  if (role !== 'owner' && !phone) throw invalid('Staff sign in to the app with their phone number, so it is required');
  if (role !== 'staff' && !email) throw invalid('Managers and owners need an email to sign in here');

  const pin = String(input.pin ?? '').trim();
  if (pin && !/^\d{4}$/.test(pin)) throw invalid('A PIN is 4 digits');
  if (!existing?.pin_hash && !pin && role !== 'owner') throw invalid('Set a 4-digit PIN');
  if (pin && branchId) {
    const holder = await findByPin(ctx.db, branchId, pin);
    if (holder && holder.id !== existing?.id) throw invalid('Someone at this branch already uses that PIN. Pick another one.');
  }
  const password = String(input.password ?? '');
  if (password && password.length < 8) throw invalid('Use at least 8 characters for the password');
  if (role !== 'staff' && !password && !existing?.password_hash) throw invalid('Set a password with at least 8 characters');

  for (const [column, value, label] of [['phone', phone, 'phone number'], ['email', email, 'email']]) {
    if (!value) continue;
    const other = await ctx.db.one(`SELECT id, role FROM users WHERE ${column} = ? AND deleted_at IS NULL`, [value]);
    if (other && other.id !== existing?.id) throw invalid(`Another account already uses that ${label}`);
  }
  const pinHash = pin ? hashSecret(pin) : existing?.pin_hash ?? null;
  const passwordHash = password ? hashSecret(password) : existing?.password_hash ?? null;
  if (existing) {
    await ctx.db.run('UPDATE users SET role = ?, name = ?, phone = ?, email = ?, branch_id = ?, pin_hash = ?, password_hash = ? WHERE id = ?', [
      role, name, phone, email, branchId, pinHash, passwordHash, existing.id,
    ]);
    // New access rules or secrets apply at once.
    if (existing.id !== actor.id) await ctx.db.run('DELETE FROM auth_tokens WHERE user_id = ?', [existing.id]);
  } else {
    await ctx.db.run('INSERT INTO users (role, name, phone, email, branch_id, pin_hash, password_hash, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', [
      role, name, phone, email, branchId, pinHash, passwordHash, ctx.now(),
    ]);
  }
}

export async function removeStaffAccount(ctx, actor, id) {
  if (actor.id === Number(id)) throw forbidden('You can’t remove your own account');
  const row = await ctx.db.run("UPDATE users SET deleted_at = ?, phone = NULL, email = NULL, pin_hash = NULL, password_hash = NULL WHERE id = ? AND role <> 'customer'", [ctx.now(), id]);
  if (row.affectedRows === 0) throw notFound('Account not found');
  await ctx.db.run('DELETE FROM auth_tokens WHERE user_id = ?', [id]);
  await ctx.db.run('DELETE FROM shifts WHERE user_id = ? AND work_date >= ?', [id, ctx.now().toISOString().slice(0, 10)]);
}
