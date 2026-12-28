// Server-side price and recipe of a customized item. Client totals are never trusted (§12).

import { recipeCost } from './costing.js';

export class PricingError extends Error {}

/**
 * @param {object} item `{price, recipe: [{ingredientId, qty}], groups: [{id, name, role, maxChoices, choices}]}`
 * @param {number[]} choiceIds
 * @param {Map<number, {unit: string, costPer1000: number}>} ingredients
 */
export function priceItem(item, choiceIds, ingredients) {
  const wanted = new Set(choiceIds);
  const picked = [];
  for (const group of item.groups) {
    let choices = group.choices.filter((c) => wanted.has(c.id));
    if (group.role === 'primary') {
      if (choices.length > 1) throw new PricingError(`Pick one ${group.name}`);
      if (choices.length === 0) choices = [group.choices.find((c) => c.isDefault) ?? group.choices[0]].filter(Boolean);
    } else if (choices.length > group.maxChoices) {
      throw new PricingError(`Pick up to ${group.maxChoices} ${group.name}`);
    }
    for (const choice of choices) {
      wanted.delete(choice.id);
      picked.push(choice);
    }
  }
  if (wanted.size > 0) throw new PricingError('That option is not available for this item');

  const usage = itemUsage(item.recipe, picked, ingredients);
  return {
    unitPrice: Math.max(0, item.price + picked.reduce((sum, c) => sum + c.priceDelta, 0)),
    unitCost: recipeCost(usage, ingredients),
    choices: picked,
    usage,
  };
}

/** Recipe × size multiplier, with swaps (oat for whole milk) and extras applied. */
export function itemUsage(recipe, choices, ingredients) {
  const multiplier = choices.reduce((m, c) => (m * (c.sizeMultiplierBp ?? 10000)) / 10000, 1);
  const totals = new Map();
  const add = (id, qty) => totals.set(id, (totals.get(id) ?? 0) + qty);
  for (const line of recipe) {
    const swap = choices.find((c) => c.replacesIngredientId === line.ingredientId && c.ingredientId);
    // A bigger drink still uses one cup and one lid.
    const scale = ingredients.get(line.ingredientId)?.unit === 'pc' ? 1 : multiplier;
    add(swap ? swap.ingredientId : line.ingredientId, Math.round(line.qty * scale));
  }
  for (const c of choices) {
    if (c.ingredientId && !c.replacesIngredientId && c.qty > 0) add(c.ingredientId, c.qty);
  }
  return [...totals].map(([ingredientId, qty]) => ({ ingredientId, qty }));
}

/** Order totals. The reward covers the most expensive drink; tax is on what's left. */
export function orderTotals(lines, { taxRateBp = 0, tipPercent = 0, hasReward = false } = {}) {
  const subtotal = lines.reduce((sum, l) => sum + l.unitPrice * l.qty, 0);
  const drinks = lines.filter((l) => l.isDrink).map((l) => l.unitPrice);
  const discount = hasReward && drinks.length > 0 ? Math.max(...drinks) : 0;
  const taxable = subtotal - discount;
  const tax = Math.round((taxable * taxRateBp) / 10000);
  const tip = Math.round((subtotal * tipPercent) / 100);
  return { subtotal, discount, tax, tip, total: taxable + tax + tip };
}
