// Costing rules from INSTRUCTIONS.md §6.6.
// Ingredient costs are stored per 1000 units (per kg, per litre, per 1000 pieces)
// so every value stays an integer.

/**
 * Cost of one cup in minor units: Σ(recipe qty × unit cost), rounded.
 * @param {{ingredientId: string, qty: number}[]} recipe
 * @param {Map<string, {costPer1000: number}>} ingredients
 */
export function recipeCost(recipe, ingredients) {
  let milli = 0;
  for (const line of recipe) {
    const ingredient = ingredients.get(line.ingredientId);
    if (!ingredient) throw new Error(`Unknown ingredient ${line.ingredientId}`);
    milli += line.qty * ingredient.costPer1000;
  }
  return Math.round(milli / 1000);
}

/** Margin in basis points: (price − cost) / price. */
export function marginBp(price, cost) {
  if (price <= 0) return 0;
  return Math.round(((price - cost) / price) * 10000);
}

/**
 * Suggested price = ceil_to_0.10(cost / (1 − target)), in minor units.
 * "0.10" is 10 minor units.
 */
export function suggestedPrice(cost, targetMarginBp) {
  if (targetMarginBp >= 10000) throw new Error('Target margin must be below 100%');
  const raw = (cost * 10000) / (10000 - targetMarginBp);
  return Math.ceil(raw / 10) * 10;
}

/**
 * Margin badge used on Menu & prices and in "To do today".
 * @returns {'below' | 'near' | 'ok'}
 */
export function marginStatus(actualBp, targetBp) {
  if (actualBp < targetBp) return 'below';
  if (actualBp < targetBp + 300) return 'near';
  return 'ok';
}
