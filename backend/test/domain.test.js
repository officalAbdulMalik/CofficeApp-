import { test } from 'node:test';
import assert from 'node:assert/strict';
import { recipeCost, marginBp, suggestedPrice, marginStatus } from '../src/domain/costing.js';
import { hoursLeft, stockStatus, reorderQty, suggestedReorder, runsOutLabel, whatsAppOrderLink } from '../src/domain/stock.js';
import { staffNeeded, hasGap, splitTips } from '../src/domain/staffing.js';
import { normalizePhone } from '../src/services/auth.js';
import { orderTotals } from '../src/domain/pricing.js';
import { addDays, openWindow, weekStart } from '../src/domain/time.js';
import { formatMoney, formatPercentBp, changeBp } from '../src/domain/money.js';

const ingredients = new Map([
  ['beans', { costPer1000: 3900 }],
  ['milk', { costPer1000: 200 }],
  ['cup', { costPer1000: 12000 }],
]);

test('recipe cost sums qty × unit cost and rounds to minor units', () => {
  const cost = recipeCost(
    [{ ingredientId: 'beans', qty: 18 }, { ingredientId: 'milk', qty: 150 }, { ingredientId: 'cup', qty: 1 }],
    ingredients,
  );
  assert.equal(cost, 112); // 70.2 + 30 + 12 = 112.2
});

test('recipe cost rejects unknown ingredients', () => {
  assert.throws(() => recipeCost([{ ingredientId: 'nope', qty: 1 }], ingredients), /Unknown ingredient/);
});

test('margin is (price − cost) / price in basis points', () => {
  assert.equal(marginBp(480, 145), 6979);
  assert.equal(marginBp(0, 10), 0);
});

test('suggested price rounds up to the next 0.10', () => {
  assert.equal(suggestedPrice(145, 7000), 490); // 483.3 → 490
  assert.equal(suggestedPrice(150, 7000), 500); // exactly 500
  assert.throws(() => suggestedPrice(100, 10000));
});

test('margin status flags below and near target', () => {
  assert.equal(marginStatus(6900, 7000), 'below');
  assert.equal(marginStatus(7100, 7000), 'near');
  assert.equal(marginStatus(7400, 7000), 'ok');
});

test('stock status: out, low under 3 hours, below par, ok', () => {
  assert.equal(stockStatus({ onHand: 0, parLevel: 10, usesPerDay: 5 }, 14), 'out');
  assert.equal(stockStatus({ onHand: 1800, parLevel: 6000, usesPerDay: 9800 }, 14), 'low');
  assert.equal(stockStatus({ onHand: 380, parLevel: 600, usesPerDay: 260 }, 14), 'reorder');
  assert.equal(stockStatus({ onHand: 5200, parLevel: 4000, usesPerDay: 2600 }, 14), 'ok');
  assert.equal(hoursLeft(10, 0, 14), Infinity);
});

test('reorder gets back to par plus a day of use', () => {
  assert.equal(reorderQty({ onHand: 380, parLevel: 600, usesPerDay: 260 }), 480);
  assert.equal(reorderQty({ onHand: 9000, parLevel: 600, usesPerDay: 260 }), 0);
});

test('suggested reorder groups lines by supplier and skips healthy stock', () => {
  const suppliers = new Map([['a', { name: 'A' }], ['b', { name: 'B' }]]);
  const levels = [
    { ingredient: { name: 'Oat', supplierId: 'a' }, onHand: 100, parLevel: 1000, usesPerDay: 1400 },
    { ingredient: { name: 'Milk', supplierId: 'a' }, onHand: 500, parLevel: 1000, usesPerDay: 100 },
    { ingredient: { name: 'Cups', supplierId: 'b' }, onHand: 5000, parLevel: 1000, usesPerDay: 100 },
  ];
  const groups = suggestedReorder(levels, suppliers, 14);
  assert.equal(groups.length, 1);
  assert.equal(groups[0].supplier.name, 'A');
  assert.deepEqual(groups[0].lines.map((l) => l.ingredient.name), ['Oat', 'Milk']);
});

test('runs-out label uses hours today, days after', () => {
  assert.equal(runsOutLabel(2.6, 14), '2 h');
  assert.equal(runsOutLabel(0.2, 14), '1 h');
  assert.equal(runsOutLabel(14, 14), '1 day');
  assert.equal(runsOutLabel(40, 14), '3 days');
  assert.equal(runsOutLabel(Infinity, 14), '—');
});

test('WhatsApp link carries the order text', () => {
  const link = whatsAppOrderLink('+92 300 0000001', 'Ember Saddar', [{ ingredient: { name: 'Oat milk', unit: 'ml' }, qty: 500 }]);
  assert.ok(link.startsWith('https://wa.me/923000000001?text='));
  assert.match(decodeURIComponent(link), /Oat milk: 500 ml/);
});

test('staffing gaps compare forecast with people on at peak', () => {
  assert.equal(staffNeeded(0), 1);
  assert.equal(staffNeeded(52), 3);
  assert.equal(hasGap(52, 2), true);
  assert.equal(hasGap(50, 2), false);
});

test('tip split is by hours and always adds up to the pool', () => {
  const split = splitTips(1000, [{ name: 'A', hours: 1 }, { name: 'B', hours: 1 }, { name: 'C', hours: 1 }]);
  assert.equal(split.reduce((sum, p) => sum + p.amount, 0), 1000);
  assert.deepEqual(split.map((p) => p.amount).sort(), [333, 333, 334]);
  assert.deepEqual(splitTips(500, [{ name: 'A', hours: 0 }]), [{ name: 'A', hours: 0, amount: 0 }]);
});

test('money formats minor units in the brand currency', () => {
  assert.equal(formatMoney(480, 'USD'), '$4.80');
  assert.match(formatMoney(480, 'PKR'), /^Rs\s480$/); // CLDR: PKR shows no decimals, same as the app
  assert.equal(changeBp(110, 100), 1000);
  assert.equal(formatPercentBp(7000), '70%');
  assert.equal(formatPercentBp(6979), '69.8%');
  assert.equal(changeBp(5, 0), 0);
});

test('phone numbers get the café’s country code', () => {
  for (const raw of ['0300 1234567', '300 1234567', '+92 300 1234567', '0092 300 1234567', '923001234567']) {
    assert.equal(normalizePhone(raw, '+92'), '+923001234567', raw);
  }
  for (const raw of ['', '12', 'hello', '+1']) assert.equal(normalizePhone(raw, '+92'), null, raw);
});

test('café hours past midnight and local days are handled', () => {
  const hours = Array(7).fill({ open: '18:00', close: '02:00' });
  const at = (iso) => openWindow(hours, new Date(iso), 'Asia/Karachi');
  assert.equal(at('2026-12-16T20:30:00Z').to.toISOString(), '2026-12-16T21:00:00.000Z'); // 01:30 local, closes at 02:00
  assert.equal(at('2026-12-16T21:30:00Z'), null); // 02:30 local
  assert.equal(addDays('2026-12-31', 1), '2027-01-01');
  assert.equal(weekStart('2026-12-20'), '2026-12-14');
});

test('the order reward covers the dearest drink and tax is on the rest', () => {
  const lines = [{ unitPrice: 500, qty: 2, isDrink: true }, { unitPrice: 900, qty: 1, isDrink: false }];
  assert.deepEqual(orderTotals(lines, { taxRateBp: 1000, hasReward: true, tipPercent: 10 }), { subtotal: 1900, discount: 500, tax: 140, tip: 190, total: 1730 });
});
