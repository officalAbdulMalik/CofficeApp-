import { Router } from 'express';
import * as sample from '../data/sample.js';

export function websiteRouter() {
  const router = Router();

  router.get('/', (req, res) => {
    const soldOut = new Set(sample.branches.flatMap((b) => sample.soldOutByBranch[b.id] ?? []));
    const soldOutAt = (itemId) =>
      sample.branches.filter((b) => (sample.soldOutByBranch[b.id] ?? []).includes(itemId)).map((b) => b.area);
    const menu = sample.categories.map((category) => ({
      ...category,
      items: sample.menuItems
        .filter((item) => item.categoryId === category.id)
        .map((item) => ({ ...item, soldOut: soldOut.has(item.id), soldOutAt: soldOutAt(item.id) })),
    }));
    res.render('website/index', {
      title: `${res.app.locals.brand.name} · Order ahead, skip the line`,
      branches: sample.branches,
      menu,
      beans: sample.beans,
      subscriptionDiscountBp: sample.beansSubscriptionDiscountBp,
      coffeePass: sample.coffeePass,
      jsonLd: jsonLd(res.app.locals.brand.name),
    });
  });

  router.get('/privacy', (req, res) => {
    res.render('website/privacy', { title: 'Privacy policy' });
  });

  return router;
}

/** schema.org data for search engines, safe to inline in a script tag. */
function jsonLd(brandName) {
  const shops = sample.branches.map((b) => ({
    '@context': 'https://schema.org',
    '@type': 'CafeOrCoffeeShop',
    name: `${brandName} ${b.area}`,
    address: b.address,
    servesCuisine: 'Coffee',
  }));
  return JSON.stringify(shops).replace(/</g, '\\u003c');
}
