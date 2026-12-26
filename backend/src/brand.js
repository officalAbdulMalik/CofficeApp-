import { readFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

// White-label config (ADR-009): the same brand.json the Flutter app uses.
// BRAND_FILE wins, then the repo's brand.json, then brand.example.json.

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');

export function loadBrand(file = process.env.BRAND_FILE) {
  const candidates = [file, path.join(repoRoot, 'brand.json'), path.join(repoRoot, 'brand.example.json')];
  const found = candidates.find((candidate) => candidate && existsSync(candidate));
  if (!found) throw new Error('No brand.json or brand.example.json found');
  const brand = JSON.parse(readFileSync(found, 'utf8'));
  return {
    name: brand.name,
    currency: brand.currency ?? 'USD',
    taxRateBp: brand.taxRateBp ?? 0,
    features: { rewards: true, coffeePass: false, onlinePayments: false, ...brand.features },
    appStoreUrl: brand.appStoreUrl ?? '#',
    playStoreUrl: brand.playStoreUrl ?? '#',
  };
}
