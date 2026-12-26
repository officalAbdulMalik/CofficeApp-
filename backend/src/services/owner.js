// Builds the view data for each owner panel screen from the sample data and
// the domain rules. Phase 2 swaps the sample module for the database.

import * as sample from '../data/sample.js';
import { recipeCost, marginBp, suggestedPrice, marginStatus } from '../domain/costing.js';
import { hoursLeft, stockStatus, suggestedReorder, runsOutLabel, whatsAppOrderLink } from '../domain/stock.js';
import { staffNeeded, hasGap, splitTips } from '../domain/staffing.js';
import { changeBp } from '../domain/money.js';

const OPEN = sample.OPEN_HOURS_PER_DAY;

export function findBranch(id) {
  return sample.branches.find((b) => b.id === Number(id)) ?? sample.branches[0];
}

export function costedMenu() {
  return sample.menuItems.map((item) => {
    const cost = recipeCost(item.recipe, sample.ingredients);
    const margin = marginBp(item.price, cost);
    return {
      ...item,
      category: sample.categories.find((c) => c.id === item.categoryId).name,
      cost,
      marginBp: margin,
      status: marginStatus(margin, item.targetMarginBp),
      suggestedPrice: suggestedPrice(cost, item.targetMarginBp),
      lines: item.recipe.map((line) => {
        const ingredient = sample.ingredients.get(line.ingredientId);
        return { ingredient, qty: line.qty, cost: Math.round((line.qty * ingredient.costPer1000) / 1000) };
      }),
    };
  });
}

export function stockView(branch) {
  const levels = sample.stockLevels(branch.id);
  const rows = levels.map((level) => {
    const hours = hoursLeft(level.onHand, level.usesPerDay, OPEN);
    return { ...level, hours, runsOut: level.onHand <= 0 ? 'Now' : runsOutLabel(hours, OPEN), status: stockStatus(level, OPEN) };
  });
  const order = { out: 0, low: 1, reorder: 2, ok: 3 };
  rows.sort((a, b) => order[a.status] - order[b.status] || a.hours - b.hours);
  const reorder = suggestedReorder(levels, sample.suppliers, OPEN).map((group) => ({
    ...group,
    whatsapp: whatsAppOrderLink(group.supplier.whatsapp, `${branch.name} ${branch.area}`, group.lines),
  }));
  return { rows, reorder };
}

export function staffView() {
  const people = sample.staff.map((person) => ({ ...person, shifts: sample.shifts[person.id] }));
  const days = sample.weekDays.map((day, i) => {
    const scheduled = people.filter((p) => p.shifts[i]).length;
    // Two shifts overlap for the peak, so peak cover is the bigger of the two halves.
    const early = people.filter((p) => p.shifts[i] && Number(p.shifts[i].split('–')[0]) < 12).length;
    const late = scheduled - early;
    const peakCover = Math.max(early, late);
    return {
      day,
      forecast: sample.forecastPeak[i],
      needed: staffNeeded(sample.forecastPeak[i]),
      peakCover,
      gap: hasGap(sample.forecastPeak[i], peakCover),
    };
  });
  const hours = people.map((p) => ({
    name: p.name,
    hours: p.shifts.filter(Boolean).reduce((sum, s) => {
      const [start, end] = s.split('–').map(Number);
      return sum + (end - start);
    }, 0),
  }));
  return {
    people,
    days,
    tips: { pool: sample.tipsThisWeek, split: splitTips(sample.tipsThisWeek, hours) },
    training: sample.training.map((t) => ({ ...t, total: people.length })),
  };
}

export function todayView(branch) {
  const day = sample.salesDay(branch);
  const menu = costedMenu();
  const orders = day.hours.reduce((sum, h) => sum + h.orders, 0);
  const lastWeekOrders = day.hours.reduce((sum, h) => sum + h.lastWeek, 0);
  const sales = orders * day.averageTicket;
  const lastWeekSales = lastWeekOrders * day.lastWeekAverageTicket;

  const sellers = Object.entries(sample.cupsToday)
    .map(([id, cups]) => {
      const item = menu.find((m) => m.id === Number(id));
      const sold = Math.round(cups * branch.salesScale);
      return { name: item.name, cups: sold, profitPerCup: item.price - item.cost, marginBp: item.marginBp };
    })
    .sort((a, b) => b.cups - a.cups)
    .slice(0, 5);

  const weightedMargin = Math.round(
    sellers.reduce((sum, s) => sum + s.marginBp * s.cups, 0) / sellers.reduce((sum, s) => sum + s.cups, 0),
  );

  return {
    stats: [
      { label: 'Sales', value: sales, money: true, changeBp: changeBp(sales, lastWeekSales) },
      { label: 'Orders', value: orders, changeBp: changeBp(orders, lastWeekOrders) },
      { label: 'Profit margin', valueBp: weightedMargin, changeBp: weightedMargin - 6900, points: true },
    ],
    todos: todoList(branch, menu),
    hours: day.hours,
    peak: Math.max(...day.hours.map((h) => Math.max(h.orders, h.lastWeek))),
    sellers,
  };
}

/** "To do today" (§6.8): low stock, margin below target, staffing gaps. */
export function todoList(branch, menu = costedMenu()) {
  const todos = [];
  for (const row of stockView(branch).rows) {
    if (row.status === 'out') {
      todos.push({ kind: 'stock', title: `${row.ingredient.name} is out`, detail: 'Items that use it are sold out.', action: 'Reorder', href: `/owner/stock?branch=${branch.id}` });
    } else if (row.status === 'low') {
      todos.push({ kind: 'stock', title: `${row.ingredient.name} runs out in ${row.runsOut}`, detail: 'At today’s pace.', action: 'Reorder', href: `/owner/stock?branch=${branch.id}` });
    }
  }
  for (const item of menu.filter((m) => m.status === 'below')) {
    todos.push({ kind: 'margin', title: `${item.name} margin is below target`, detail: `${(item.marginBp / 100).toFixed(1)}% vs ${item.targetMarginBp / 100}% target.`, action: 'Fix price', href: `/owner/menu?branch=${branch.id}&item=${item.id}` });
  }
  for (const day of staffView().days.filter((d) => d.gap)) {
    todos.push({ kind: 'staff', title: `${day.day} is short-staffed`, detail: `${day.forecast} orders/hour forecast, ${day.peakCover} on at peak.`, action: 'Add shift', href: `/owner/staff?branch=${branch.id}` });
  }
  return todos;
}

export function customersView() {
  return { segments: sample.segments, rules: sample.programRules, campaigns: sample.campaigns };
}
