import express, { Router } from 'express';
import { AppError, forbidden, notFound } from '../errors.js';
import { addDays, dayBounds, zoned } from '../domain/time.js';
import * as auth from '../services/auth.js';
import { listBranches, setOrderingMode } from '../services/branches.js';
import { loadCategories, loadGroups, loadIngredients, loadItems, withCosting } from '../services/catalog.js';
import { cancelCampaign, createCampaign, customersView } from '../services/campaigns.js';
import * as menuAdmin from '../services/menuAdmin.js';
import { cancelOrder } from '../services/orders.js';
import { businessDate, closeDay, dayReport, todayView } from '../services/reports.js';
import { saveBranch, saveBrand } from '../services/settings.js';
import { publishShifts, removeStaffAccount, saveShift, saveStaffAccount, setTraining, staffView } from '../services/staff.js';
import { cancelPurchaseOrder, receivePurchaseOrder, recordStock, sendPurchaseOrder, setParLevel, setSoldOut, stockView } from '../services/stock.js';

const NAV = [
  { id: 'today', label: 'Today', href: '/owner' },
  { id: 'menu', label: 'Menu & prices', href: '/owner/menu' },
  { id: 'stock', label: 'Stock', href: '/owner/stock' },
  { id: 'staff', label: 'Staff', href: '/owner/staff' },
  { id: 'customers', label: 'Customers & rewards', href: '/owner/customers' },
  { id: 'settings', label: 'Settings', href: '/owner/settings' },
];
const COOKIE = 'brewline_panel';
const FLASH = 'brewline_flash';

function cookies(req) {
  return Object.fromEntries(
    (req.get('cookie') ?? '').split(';').map((c) => c.trim().split('=')).filter((p) => p.length === 2).map(([k, v]) => {
      try {
        return [k, decodeURIComponent(v)];
      } catch {
        return [k, ''];
      }
    }),
  );
}

export function ownerRouter(ctx) {
  const router = Router();
  const cookieOptions = { httpOnly: true, sameSite: 'lax', secure: ctx.config.publicUrl.startsWith('https://'), path: '/owner' };

  router.use(express.urlencoded({ extended: false, limit: '200kb' }));
  router.use((req, res, next) => {
    res.set({ 'X-Robots-Tag': 'noindex, nofollow', 'Cache-Control': 'no-store' });
    req.body ??= {};
    // Forms only count when they come from this site.
    const origin = req.get('origin');
    if (req.method === 'POST' && origin && origin !== 'null' && ![req.get('host'), new URL(ctx.config.publicUrl).host].includes(new URL(origin).host)) {
      throw forbidden('This form came from another site');
    }
    next();
  });

  router.get('/login', (req, res) => res.render('owner/login', { title: 'Sign in', error: null, email: '' }));
  router.post('/login', async (req, res) => {
    try {
      const token = await auth.panelSignIn(ctx, req.body.email, req.body.password);
      res.cookie(COOKIE, token, { ...cookieOptions, maxAge: 14 * 86400000 });
      res.redirect(303, '/owner');
    } catch (error) {
      if (!(error instanceof AppError)) throw error;
      res.status(error.status).render('owner/login', { title: 'Sign in', error: error.message, email: String(req.body.email ?? '') });
    }
  });

  router.use(async (req, res, next) => {
    const jar = cookies(req);
    const user = await auth.userForToken(ctx, jar[COOKIE], 'panel');
    if (!user || !['owner', 'manager'].includes(user.role)) return res.redirect(303, '/owner/login');
    req.user = user;
    req.panelToken = jar[COOKIE];
    const all = await listBranches(ctx, { includeInactive: false });
    const branches = user.role === 'owner' ? all : all.filter((b) => b.id === user.branchId);
    if (branches.length === 0) throw forbidden('Ask the owner to assign you to a branch');
    const branch = branches.find((b) => b.id === Number(req.query.branch)) ?? branches.find((b) => b.id === user.branchId) ?? branches[0];
    const withBranch = (href) => {
      const [path, hash] = href.split('#');
      return `${path}${path.includes('?') ? '&' : '?'}branch=${branch.id}${hash ? `#${hash}` : ''}`;
    };
    req.branch = branch;
    let flash = null;
    if (jar[FLASH]) {
      try {
        flash = JSON.parse(jar[FLASH]);
      } catch { /* an unreadable message is not worth an error */ }
      res.clearCookie(FLASH, cookieOptions);
    }
    Object.assign(res.locals, {
      user, branch, branches, withBranch, flash,
      nav: NAV.filter((n) => n.id !== 'settings' || user.role === 'owner'),
      localTime: (instant) => { const z = zoned(instant, branch.timezone); return `${z.date} ${z.time}`; },
    });
    next();
  });

  const ownerOnly = (req, res, next) => next(req.user.role === 'owner' ? undefined : forbidden('Only the owner can change settings'));
  const flash = (res, kind, text) => res.cookie(FLASH, JSON.stringify({ kind, text }), { ...cookieOptions, maxAge: 60000 });

  /** Runs a form action, then goes back to `to` with the outcome shown at the top. */
  const action = (to, run) => async (req, res) => {
    const target = (result) => res.locals.withBranch(typeof to === 'function' ? to(req, result) : to);
    try {
      const { message, result } = (await run(req, res)) ?? {};
      if (res.headersSent) return;
      if (message) flash(res, 'good', message);
      res.redirect(303, target(result));
    } catch (error) {
      if (!(error instanceof AppError)) throw error;
      flash(res, 'bad', error.message);
      res.redirect(303, target());
    }
  };
  const idOf = (req) => Number(req.params.id) || 0;

  router.post('/logout', async (req, res) => {
    await auth.revokeToken(ctx, req.panelToken);
    res.clearCookie(COOKIE, cookieOptions);
    res.redirect(303, '/owner/login');
  });

  // ---- Today ----
  router.get('/', async (req, res) => {
    res.render('owner/today', { page: 'today', title: 'Today', ...(await todayView(ctx, req.branch)) });
  });
  router.post('/mode', action('/owner', async (req) => {
    await setOrderingMode(ctx, req.branch.id, req.body.mode);
    return { message: { on: 'App orders are on.', busy: 'App orders are on, with 10 extra minutes.', off: 'App orders are paused.' }[req.body.mode] };
  }));
  router.get('/orders', async (req, res) => {
    const today = zoned(ctx.now(), req.branch.timezone).date;
    const date = /^\d{4}-\d\d-\d\d$/.test(req.query.date ?? '') && !Number.isNaN(Date.parse(req.query.date)) ? req.query.date : today;
    res.render('owner/orders', { page: 'today', title: 'Orders', date, today, prev: addDays(date, -1), next: addDays(date, 1), orders: await ordersOn(ctx, req.branch, date) });
  });
  router.post('/orders/:id/cancel', action((req) => `/owner/orders?date=${encodeURIComponent(req.body.date ?? '')}`, async (req) => {
    const order = await cancelOrder(ctx, req.user, idOf(req), { reason: req.body.reason });
    return { message: `Order ${order.code} is cancelled${order.payment.status === 'refunded' ? '. Give the customer their money back' : ''}.` };
  }));
  router.get('/close-day', async (req, res) => {
    const date = businessDate(ctx, req.branch);
    const past = await ctx.db.all(
      'SELECT d.*, u.name AS by_name FROM day_closes d JOIN users u ON u.id = d.closed_by WHERE d.branch_id = ? ORDER BY d.close_date DESC LIMIT 14',
      [req.branch.id],
    );
    res.render('owner/close-day', { page: 'today', title: 'Close the day', report: await dayReport(ctx, req.branch, date), past });
  });
  router.post('/close-day', action('/owner/close-day', async (req) => {
    await closeDay(ctx, req.branch, req.user, { countedCash: menuAdmin.parseMoney(req.body.cash, ctx.currencyDigits, 'Cash in the drawer'), note: req.body.note });
    return { message: 'The day is closed.' };
  }));

  // ---- Menu & prices ----
  router.get('/menu', async (req, res) => {
    const ingredients = await loadIngredients(ctx.db);
    const items = withCosting(await loadItems(ctx.db, { branchId: req.branch.id, includeInactive: true }), ingredients);
    const isNew = req.query.item === 'new';
    const selected = isNew ? null : items.find((i) => i.id === Number(req.query.item)) ?? items[0] ?? null;
    res.render('owner/menu', {
      page: 'menu', title: 'Menu & prices', items, selected, isNew,
      groups: [...(await loadGroups(ctx.db)).values()], categories: await loadCategories(ctx.db), ingredients: [...ingredients.values()],
    });
  });
  const toItem = (req, result) => `/owner/menu?item=${result ?? (idOf(req) || 'new')}`;
  router.post('/menu/items', action(toItem, async (req) => ({ result: await menuAdmin.saveItem(ctx, null, req.body), message: 'Item added. Now add its recipe so you can see the margin.' })));
  router.post('/menu/items/:id', action(toItem, async (req) => { await menuAdmin.saveItem(ctx, idOf(req), req.body); return { message: 'Item saved.' }; }));
  router.post('/menu/items/:id/recipe', action(toItem, async (req) => { await menuAdmin.saveRecipe(ctx, idOf(req), req.body); return { message: 'Recipe saved.' }; }));
  router.post('/menu/items/:id/price', action(toItem, async (req) => ({ message: `Price updated to ${req.app.locals.money(await menuAdmin.applySuggestedPrice(ctx, idOf(req)))}.` })));
  router.post('/menu/items/:id/sold-out', action(toItem, async (req) => {
    const soldOut = req.body.sold_out === '1';
    await setSoldOut(ctx, req.branch.id, idOf(req), soldOut);
    return { message: soldOut ? `Marked sold out at ${req.branch.area}.` : `Back on sale at ${req.branch.area}.` };
  }));
  router.get('/menu/options', async (req, res) => {
    res.render('owner/options', { page: 'menu', title: 'Options & categories', groups: [...(await loadGroups(ctx.db)).values()], categories: await loadCategories(ctx.db) });
  });
  const options = '/owner/menu/options';
  router.post('/menu/categories', action(options, async (req) => { await menuAdmin.saveCategory(ctx, null, req.body); return { message: 'Category added.' }; }));
  router.post('/menu/categories/:id', action(options, async (req) => { await menuAdmin.saveCategory(ctx, idOf(req), req.body); return { message: 'Category saved.' }; }));
  router.post('/menu/groups', action(options, async (req) => { await menuAdmin.saveGroup(ctx, null, req.body); return { message: 'Option added.' }; }));
  router.post('/menu/groups/:id', action(options, async (req) => { await menuAdmin.saveGroup(ctx, idOf(req), req.body); return { message: 'Option saved.' }; }));
  router.post('/menu/groups/:id/choices', action(options, async (req) => { await menuAdmin.saveChoice(ctx, idOf(req), null, req.body); return { message: 'Choice added.' }; }));
  router.post('/menu/groups/:id/choices/:choiceId', action(options, async (req) => {
    await menuAdmin.saveChoice(ctx, idOf(req), Number(req.params.choiceId), req.body);
    return { message: req.body.remove ? 'Choice removed.' : 'Choice saved.' };
  }));

  // ---- Stock ----
  router.get('/stock', async (req, res) => {
    res.render('owner/stock', { page: 'stock', title: 'Stock', ...(await stockView(ctx, req.branch)) });
  });
  const stock = '/owner/stock';
  router.post('/stock/record', action(stock, async (req) => {
    await recordStock(ctx, req.branch, { ingredientId: Number(req.body.ingredient_id) || 0, type: req.body.type, qty: Number(String(req.body.qty ?? '').trim() || NaN), note: String(req.body.note ?? '').trim().slice(0, 100), userId: req.user.id });
    return { message: { delivery: 'Delivery added to stock.', waste: 'Waste logged.', count: 'Count saved.' }[req.body.type] };
  }));
  router.post('/stock/order/:id', async (req, res) => {
    try {
      res.redirect(303, await sendPurchaseOrder(ctx, req.branch, idOf(req)));
    } catch (error) {
      if (!(error instanceof AppError)) throw error;
      flash(res, 'bad', error.message);
      res.redirect(303, res.locals.withBranch(stock));
    }
  });
  router.post('/stock/purchase/:id/receive', action(stock, async (req) => { await receivePurchaseOrder(ctx, req.branch, idOf(req), req.user.id); return { message: 'Delivery received and added to stock.' }; }));
  router.post('/stock/purchase/:id/cancel', action(stock, async (req) => { await cancelPurchaseOrder(ctx, req.branch, idOf(req)); return { message: 'Supplier order cancelled here. Tell the supplier too.' }; }));
  const supplies = '/owner/stock/supplies';
  router.get('/stock/supplies', async (req, res) => {
    const view = await stockView(ctx, req.branch);
    res.render('owner/supplies', { page: 'stock', title: 'Ingredients & suppliers', rows: view.rows.sort((a, b) => a.ingredient.name.localeCompare(b.ingredient.name)), suppliers: view.suppliers });
  });
  router.post('/stock/ingredients', action(supplies, async (req) => { await menuAdmin.saveIngredient(ctx, null, req.body); return { message: 'Ingredient added.' }; }));
  router.post('/stock/ingredients/:id', action(supplies, async (req) => {
    await menuAdmin.saveIngredient(ctx, idOf(req), req.body);
    await setParLevel(ctx, req.branch, idOf(req), Number(String(req.body.par_level ?? '').trim() || NaN));
    return { message: 'Ingredient saved.' };
  }));
  router.post('/stock/suppliers', action(supplies, async (req) => { await menuAdmin.saveSupplier(ctx, null, req.body); return { message: 'Supplier added.' }; }));
  router.post('/stock/suppliers/:id', action(supplies, async (req) => { await menuAdmin.saveSupplier(ctx, idOf(req), req.body); return { message: 'Supplier saved.' }; }));

  // ---- Staff ----
  const toWeek = (req) => `/owner/staff?week=${encodeURIComponent(req.body.week ?? '')}`;
  router.get('/staff', async (req, res) => res.render('owner/staff', { page: 'staff', title: 'Staff', ...(await staffView(ctx, req.branch, req.query.week)) }));
  router.post('/staff/shifts', action(toWeek, async (req) => {
    const { user_id: userId, date } = req.body;
    const clear = Boolean(req.body.clear);
    await saveShift(ctx, req.branch, { userId, date, starts: clear ? '' : req.body.starts, ends: clear ? '' : req.body.ends });
    return { message: clear ? 'Shift removed.' : 'Shift saved. Publish the week when it’s ready.' };
  }));
  router.post('/staff/publish', action(toWeek, async (req) => {
    if (!/^\d{4}-\d\d-\d\d$/.test(req.body.week ?? '')) throw notFound('Week not found');
    await publishShifts(ctx, req.branch, req.body.week);
    return { message: 'Shifts published. Staff can see them in the app.' };
  }));
  router.post('/staff/training', action(toWeek, async (req) => { await setTraining(ctx, Number(req.body.task_id), Number(req.body.user_id), req.body.done === '1'); }));

  // ---- Customers & rewards ----
  const renderCustomers = async (res, extra = {}) => res.render('owner/customers', { page: 'customers', title: 'Customers & rewards', ...(await customersView(ctx)), draft: null, error: null, ...extra });
  router.get('/customers', (req, res) => renderCustomers(res));
  router.post('/customers/campaigns', async (req, res) => {
    try {
      const c = await createCampaign(ctx, req.user, req.body);
      flash(res, 'good', c.status === 'scheduled' ? 'Campaign scheduled.' : `Sent to ${c.sent_count} customer${c.sent_count === 1 ? '' : 's'}${c.failed_count ? `, ${c.failed_count} failed` : ''}.`);
      res.redirect(303, res.locals.withBranch('/owner/customers'));
    } catch (error) {
      if (!(error instanceof AppError)) throw error;
      res.status(error.status);
      await renderCustomers(res, { draft: req.body, error: error.message });
    }
  });
  router.post('/customers/campaigns/:id/cancel', action('/owner/customers', async (req) => { await cancelCampaign(ctx, idOf(req)); return { message: 'Campaign cancelled.' }; }));
  router.post('/customers/messages/:id/done', action('/owner/customers#messages', async (req) => {
    await ctx.db.run("UPDATE support_messages SET status = 'done' WHERE id = ?", [idOf(req)]);
    return { message: 'Message marked as answered.' };
  }));

  // ---- Settings (owner only) ----
  const settings = '/owner/settings';
  router.use('/settings', ownerOnly);
  router.get('/settings', async (req, res) => {
    const accounts = await ctx.db.all("SELECT u.*, b.area FROM users u LEFT JOIN branches b ON b.id = u.branch_id WHERE u.role <> 'customer' AND u.deleted_at IS NULL ORDER BY FIELD(u.role, 'owner','manager','staff'), u.name");
    res.render('owner/settings', { page: 'settings', title: 'Settings', accounts, hasSms: ctx.messenger.supports('sms'), hasWhatsapp: ctx.messenger.supports('whatsapp') });
  });
  router.post('/settings/brand', action(settings, async (req) => { await saveBrand(ctx, req.body); return { message: 'Brand saved.' }; }));
  router.post('/settings/branches', action(settings, async (req) => { await saveBranch(ctx, null, req.body); return { message: 'Branch added.' }; }));
  router.post('/settings/branches/:id', action(settings, async (req) => { await saveBranch(ctx, idOf(req), req.body); return { message: 'Branch saved.' }; }));
  router.post('/settings/accounts', action(settings, async (req) => { await saveStaffAccount(ctx, req.user, null, req.body); return { message: 'Account added.' }; }));
  router.post('/settings/accounts/:id', action(settings, async (req) => { await saveStaffAccount(ctx, req.user, idOf(req), req.body); return { message: 'Account saved.' }; }));
  router.post('/settings/accounts/:id/remove', action(settings, async (req) => { await removeStaffAccount(ctx, req.user, idOf(req)); return { message: 'Account removed.' }; }));
  router.post('/settings/password', action(settings, async (req) => { await auth.changePassword(ctx, req.user, req.body.current, req.body.next, req.panelToken); return { message: 'Password changed. Other devices are signed out.' }; }));

  return router;
}

async function ordersOn(ctx, branch, date) {
  const { from, to } = dayBounds(date, branch.timezone);
  return ctx.db.all(
    `SELECT o.*, p.status AS payment_status, p.method,
       (SELECT GROUP_CONCAT(CONCAT(IF(i.qty > 1, CONCAT(i.qty, '× '), ''), i.name) ORDER BY i.id SEPARATOR ', ') FROM order_items i WHERE i.order_id = o.id) AS items
     FROM orders o LEFT JOIN payments p ON p.order_id = o.id WHERE o.branch_id = ? AND o.created_at >= ? AND o.created_at < ? ORDER BY o.created_at DESC LIMIT 500`,
    [branch.id, from, to],
  );
}
