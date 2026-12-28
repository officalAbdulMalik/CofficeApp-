import { readFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

// White-label config (ADR-009): the same brand.json the Flutter app uses.
// BRAND_FILE wins, then the repo's brand.json, then brand.example.json.
// Values saved on the owner panel's Settings screen win over the file.

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');

export function normalizeBrand(brand) {
  return {
    name: brand.name,
    shortName: brand.shortName || String(brand.name).split(' ')[0],
    city: brand.city ?? '',
    currency: brand.currency ?? 'USD',
    countryCode: brand.countryCode ?? '+92',
    taxRateBp: brand.taxRateBp ?? 0,
    accentColor: brand.accentColor ?? '',
    beansDiscountBp: brand.beansDiscountBp ?? 1000,
    features: { rewards: true, coffeePass: false, onlinePayments: false, ...brand.features },
    appStoreUrl: brand.appStoreUrl ?? '',
    playStoreUrl: brand.playStoreUrl ?? '',
  };
}

export function loadBrand(file = process.env.BRAND_FILE) {
  const candidates = [file, path.join(repoRoot, 'brand.json'), path.join(repoRoot, 'brand.example.json')];
  const found = candidates.find((candidate) => candidate && existsSync(candidate));
  if (!found) throw new Error('No brand.json or brand.example.json found');
  return normalizeBrand(JSON.parse(readFileSync(found, 'utf8')));
}
