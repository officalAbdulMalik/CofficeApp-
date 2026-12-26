import { Router } from 'express';
import * as sample from '../data/sample.js';
import * as owner from '../services/owner.js';

const nav = [
  { id: 'today', label: 'Today', href: '/owner' },
  { id: 'menu', label: 'Menu & prices', href: '/owner/menu' },
  { id: 'stock', label: 'Stock', href: '/owner/stock' },
  { id: 'staff', label: 'Staff', href: '/owner/staff' },
  { id: 'customers', label: 'Customers & rewards', href: '/owner/customers' },
  { id: 'settings', label: 'Settings', href: '/owner/settings' },
];

export function ownerRouter() {
  const router = Router();

  // The panel is private: keep it out of search engines.
  // Sign-in (email + password + 2FA, ADR-011) arrives with the API in Phase 2.
  router.use((req, res, next) => {
    res.set('X-Robots-Tag', 'noindex, nofollow');
    const branch = owner.findBranch(req.query.branch ?? 1);
    res.locals.branch = branch;
    res.locals.branches = sample.branches;
    res.locals.nav = nav;
    res.locals.withBranch = (href) => `${href}${href.includes('?') ? '&' : '?'}branch=${branch.id}`;
    next();
  });

  router.get('/', (req, res) => {
    res.render('owner/today', { page: 'today', title: 'Today', ...owner.todayView(res.locals.branch) });
  });

  router.get('/close-day', (req, res) => {
    const view = owner.todayView(res.locals.branch);
    res.render('owner/close-day', { page: 'today', title: 'Close the day', ...view });
  });

  router.get('/menu', (req, res) => {
    const items = owner.costedMenu();
    const selected = items.find((i) => i.id === Number(req.query.item)) ?? items[0];
    res.render('owner/menu', {
      page: 'menu',
      title: 'Menu & prices',
      items,
      selected,
      modifierGroups: sample.modifierGroups,
      saved: req.query.saved === '1',
    });
  });

  router.post('/menu/:id/price', (req, res) => {
    const item = sample.menuItems.find((i) => i.id === Number(req.params.id));
    if (!item) return res.status(404).send('Item not found');
    const costed = owner.costedMenu().find((i) => i.id === item.id);
    item.price = costed.suggestedPrice; // server-side price, never trusted from the form
    res.redirect(303, res.locals.withBranch(`/owner/menu?item=${item.id}&saved=1`));
  });

  router.get('/stock', (req, res) => {
    res.render('owner/stock', { page: 'stock', title: 'Stock', ...owner.stockView(res.locals.branch) });
  });

  router.get('/staff', (req, res) => {
    res.render('owner/staff', { page: 'staff', title: 'Staff', ...owner.staffView() });
  });

  router.get('/customers', (req, res) => {
    res.render('owner/customers', {
      page: 'customers',
      title: 'Customers & rewards',
      ...owner.customersView(),
      draft: null,
    });
  });

  router.post('/customers/campaigns', (req, res) => {
    const segment = sample.segments.find((s) => s.id === req.body.segment) ?? sample.segments[0];
    const draft = {
      segment,
      channel: ['push', 'whatsapp', 'sms', 'email'].includes(req.body.channel) ? req.body.channel : 'push',
      message: String(req.body.message ?? '').slice(0, 300),
      offer: String(req.body.offer ?? '').slice(0, 80),
      expiry: String(req.body.expiry ?? ''),
      sendAt: String(req.body.sendAt ?? ''),
    };
    res.status(draft.message ? 200 : 422).render('owner/customers', {
      page: 'customers',
      title: 'Customers & rewards',
      ...owner.customersView(),
      draft,
    });
  });

  router.get('/settings', (req, res) => {
    res.render('owner/settings', { page: 'settings', title: 'Settings' });
  });

  return router;
}
