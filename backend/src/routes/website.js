import { Router } from 'express';
import { fileURLToPath } from 'node:url';
import { listBranches } from '../services/branches.js';
import { loadCategories, loadItems } from '../services/catalog.js';
import { getOrderByToken } from '../services/orders.js';
import { zoned } from '../domain/time.js';

const moneyModule = fileURLToPath(new URL('../domain/money.js', import.meta.url));

export function websiteRouter(ctx) {
  const router = Router();

  // The browser formats prices with the same code as the server.
  router.get('/js/money.js', (req, res) => res.sendFile(moneyModule));

  router.get('/', async (req, res) => {
    const branches = await listBranches(ctx);
    const soldOutAt = new Map();
    for (const branch of branches) {
      for (const item of await loadItems(ctx.db, { branchId: branch.id, channel: 'web' })) {
        if (item.soldOut) soldOutAt.set(item.id, [...(soldOutAt.get(item.id) ?? []), branch.area]);
      }
    }
    const items = (await loadItems(ctx.db, { channel: 'web' })).map((i) => ({ ...i, soldOutAt: soldOutAt.get(i.id) ?? [] }));
    const menu = (await loadCategories(ctx.db))
      .map((c) => ({ ...c, items: items.filter((i) => i.categoryId === c.id && i.kind !== 'beans') }))
      .filter((c) => c.items.length > 0);
    res.render('website/index', {
      title: `${ctx.brand.name} · Order ahead, skip the line`,
      script: 'order',
      branches: branches.map((b) => ({ ...b, reopens: b.isOpen ? null : opensLabel(b, ctx.now()) })),
      menu,
      beans: items.filter((i) => i.kind === 'beans'),
      jsonLd: jsonLd(ctx, branches),
    });
  });

  router.get('/account', (req, res) => res.render('website/account', { title: `Your account · ${ctx.brand.name}`, script: 'account', noindex: true }));
  router.get('/privacy', (req, res) => res.render('website/privacy', { title: `Privacy policy · ${ctx.brand.name}` }));

  const orderPage = (view, script) => async (req, res) => {
    const order = await getOrderByToken(ctx, req.params.token);
    const branch = await ctx.db.one('SELECT area, address, phone, map_url, timezone FROM branches WHERE id = ?', [order.branch.id]);
    const local = (instant) => zoned(instant, branch.timezone);
    // The link is the only key to this page, so keep it out of caches and referrers.
    res.set({ 'Cache-Control': 'no-store', 'X-Robots-Tag': 'noindex, nofollow', 'Referrer-Policy': 'no-referrer' });
    res.render(view, {
      title: `Order ${order.code} · ${ctx.brand.name}`, script, order, branch, token: req.params.token, noindex: true,
      placedAt: local(order.placed_at), pickupAt: local(order.pickup_at),
    });
  };
  router.get('/track/:token', orderPage('website/track', 'track'));
  router.get('/receipt/:token', orderPage('website/receipt', 'receipt'));

  router.get('/robots.txt', (req, res) => {
    res.type('text').send(`User-agent: *\nDisallow: /owner\nDisallow: /account\nDisallow: /track/\nDisallow: /receipt/\n`);
  });
  return router;
}

/** "Opens 07:00" for a closed branch, or "Closed today". */
function opensLabel(branch, now) {
  if (!branch.isManuallyOpen) return 'Closed for now';
  const local = zoned(now, branch.timezone);
  const weekday = (new Date(`${local.date}T00:00:00Z`).getUTCDay() + 6) % 7;
  const today = branch.hours[weekday];
  if (today && local.time < today.open) return `Opens ${today.open}`;
  const tomorrow = branch.hours[(weekday + 1) % 7];
  return tomorrow ? `Opens tomorrow ${tomorrow.open}` : 'Closed';
}

/** schema.org data for search engines, safe to inline in a script tag. */
function jsonLd(ctx, branches) {
  const shops = branches.map((b) => ({
    '@context': 'https://schema.org',
    '@type': 'CafeOrCoffeeShop',
    name: `${ctx.brand.name} ${b.area}`,
    address: b.address,
    telephone: b.phone || undefined,
    servesCuisine: 'Coffee',
  }));
  return JSON.stringify(shops).replace(/</g, '\\u003c');
}
