import { api, ApiError, el, errorLine, field, guard, isSignedIn, live, money, sheet, signIn, store, toast } from '/js/shared.js';

// Ordering on the homepage: menu state per branch, item options, cart and checkout.

const CART = 'brewline.cart';
const BRANCH = 'brewline.branch';
const branchSelect = document.querySelector('#order-branch');
const cartBar = document.querySelector('#cart-bar');
let menu = null; // the chosen branch's menu
let branches = [];
let cart = store.get(CART) ?? []; // [{item_id, choice_ids, qty}]

const items = () => new Map((menu?.items ?? []).map((i) => [i.id, i]));
const branch = () => branches.find((b) => b.id === Number(branchSelect.value));
const isDrink = (item) => item.kind !== 'bakery' && item.kind !== 'beans';

/** A cart line with its item, or null once the item left the menu. */
function resolve(line) {
  const item = items().get(line.item_id);
  if (!item) return null;
  const choices = item.groups.flatMap((g) => g.choices).filter((c) => line.choice_ids.includes(c.id));
  return { line, item, choices, unit: item.price + choices.reduce((sum, c) => sum + c.price_delta, 0) };
}

function saveCart() {
  cart = cart.filter((l) => l.qty > 0);
  store.set(CART, cart.length ? cart : null);
  const count = cart.reduce((n, l) => n + l.qty, 0);
  cartBar.hidden = count === 0;
  if (!menu) return;
  const total = cart.map(resolve).filter(Boolean).reduce((sum, r) => sum + r.unit * r.line.qty, 0);
  cartBar.replaceChildren(el('span', {}, `View cart · ${count} item${count === 1 ? '' : 's'}`), el('span', { class: 'num' }, money(total)));
}

async function loadMenu() {
  menu = await api(`/menu?branch_id=${branchSelect.value}&channel=web`);
  const known = items();
  document.querySelectorAll('[data-item]').forEach((card) => {
    const item = known.get(Number(card.dataset.item));
    const isOut = !item || item.sold_out;
    card.classList.toggle('sold-out', isOut);
    card.querySelectorAll('button').forEach((b) => { b.disabled = isOut; });
    const pill = card.querySelector('[data-sold-out]');
    pill.hidden = !isOut;
    pill.textContent = 'Sold out';
    if (item) card.querySelector('.price').textContent = money(item.price);
  });
  saveCart();
}

async function loadBranches() {
  branches = (await api('/branches')).branches;
  for (const b of branches) {
    const box = document.querySelector(`[data-wait="${b.id}"]`);
    if (!box) continue;
    const canOrder = b.is_open && b.app_ordering_mode !== 'off';
    const [label, tone] = !b.is_open ? ['Closed', 'plain'] : { on: ['Open', 'ok'], busy: ['Busy', 'warn'], off: ['App orders paused', 'bad'] }[b.app_ordering_mode];
    box.querySelector('.pill').className = `pill pill-${tone}`;
    box.querySelector('.pill').textContent = label;
    if (canOrder) box.querySelector('.wait-min').replaceChildren(`${b.wait_minutes} min`, el('small', {}, 'ready in'));
    else if (b.is_open) box.querySelector('.wait-min').replaceChildren('—', el('small', {}, 'Back soon'));
  }
}

function addLine(line) {
  const same = cart.find((l) => l.item_id === line.item_id && l.choice_ids.join() === line.choice_ids.join());
  if (same) same.qty = Math.min(50, same.qty + line.qty);
  else cart.push(line);
  saveCart();
  toast('Added to your cart');
}

function stepper(value, onChange, { min = 1, label }) {
  const output = el('output', { class: 'num' }, String(value));
  const step = (by) => {
    value = Math.min(50, Math.max(min, value + by));
    output.textContent = value;
    onChange(value);
  };
  return el(
    'div', { class: 'stepper', role: 'group', 'aria-label': label },
    el('button', { type: 'button', 'aria-label': 'One less', onclick: () => step(-1) }, '−'), output,
    el('button', { type: 'button', 'aria-label': 'One more', onclick: () => step(1) }, '+'),
  );
}

function openItem(item) {
  if (item.groups.length === 0) return addLine({ item_id: item.id, choice_ids: [], qty: 1 });
  sheet(item.name, (body, close) => {
    let qty = 1;
    const button = el('button', { class: 'btn btn-primary', type: 'submit' });
    const picked = () => [...form.querySelectorAll('.choice input:checked')].map((i) => Number(i.value)).sort((a, b) => a - b);
    const update = () => {
      for (const group of item.groups.filter((g) => g.role === 'extras')) {
        const boxes = [...form.querySelectorAll(`input[name="g${group.id}"]`)];
        const isFull = boxes.filter((b) => b.checked).length >= group.max;
        boxes.forEach((b) => { b.disabled = isFull && !b.checked; });
      }
      const { unit } = resolve({ item_id: item.id, choice_ids: picked() }) ?? { unit: item.price };
      button.textContent = `Add to cart · ${money(unit * qty)}`;
    };
    const form = el(
      'form', {
        onchange: update,
        onsubmit: (event) => { event.preventDefault(); addLine({ item_id: item.id, choice_ids: picked(), qty }); close(); },
      },
      item.long_description || item.description ? el('p', { class: 'muted' }, item.long_description || item.description) : null,
      item.groups.map((g) => {
        const first = g.choices.find((c) => c.is_default) ?? g.choices[0];
        return el(
          'fieldset', {}, el('legend', {}, g.role === 'extras' ? `${g.name} (up to ${g.max})` : g.name),
          el('div', { class: 'choice-grid' }, g.choices.map((c) => el(
            'label', { class: 'choice' },
            el('input', { type: g.role === 'extras' ? 'checkbox' : 'radio', name: `g${g.id}`, value: c.id, checked: g.role !== 'extras' && c === first }),
            el('span', {}, c.name, c.price_delta ? el('small', { class: 'num' }, `${c.price_delta > 0 ? '+' : '−'}${money(Math.abs(c.price_delta))}`) : null),
          ))),
        );
      }),
      stepper(1, (v) => { qty = v; update(); }, { label: 'Quantity' }),
      button,
    );
    body.append(form);
    update();
  });
}

/** What checkout needs from the server for a signed-in customer. */
async function checkoutData() {
  const [{ slots }, rewards] = await Promise.all([
    branch()?.is_open ? api(`/slots?branch_id=${branchSelect.value}`) : { slots: [] },
    isSignedIn() ? api('/me/rewards').catch(() => null) : null,
  ]);
  return { slots, rewards: rewards?.rewards ?? [] };
}

let orderKey = null; // the same key is reused when a send is retried, so nobody gets two orders

function openCart() {
  sheet('Your cart', async (body, close) => {
    let data = { slots: [], rewards: [] };
    let pickupAt = '';
    let rewardId = '';
    const error = errorLine();
    const reload = async () => {
      await loadBranches();
      data = await checkoutData();
    };

    const render = () => {
      const lines = cart.map(resolve);
      const known = lines.filter(Boolean);
      if (cart.length === 0) {
        body.replaceChildren(el('p', { class: 'muted' }, 'Your cart is empty.'), el('button', { class: 'btn btn-secondary', type: 'button', onclick: () => close() }, 'Back to the menu'));
        return;
      }
      const b = branch();
      const subtotal = known.reduce((sum, r) => sum + r.unit * r.line.qty, 0);
      const drinks = known.filter((r) => isDrink(r.item)).map((r) => r.unit);
      if (drinks.length === 0) rewardId = '';
      const discount = rewardId ? Math.max(...drinks) : 0;
      const tax = Math.round(((subtotal - discount) * menu.tax_rate_bp) / 10000);
      const blocked = !b ? 'Pick a branch' : !b.is_open ? `${b.area} is closed right now. Pick another branch or come back when it opens.`
        : b.app_ordering_mode === 'off' ? `App orders at ${b.area} are paused. Back soon!`
          : lines.some((r) => !r || r.item.sold_out) ? 'Remove the sold out items to continue.' : null;
      const button = el('button', { class: 'btn btn-primary', type: 'submit', disabled: Boolean(blocked) }, isSignedIn() ? `Place order · ${money(subtotal - discount + tax)}` : 'Sign in to order');
      const time = (iso) => new Date(iso).toLocaleTimeString([], { hour: 'numeric', minute: '2-digit', timeZone: b.timezone });
      const choice = (name, value, current, label, isOff, onpick) => el(
        'label', { class: 'choice' },
        el('input', { type: 'radio', name, value, checked: value === current, disabled: isOff, onchange: () => onpick(value) }), el('span', { class: 'num' }, label),
      );

      body.replaceChildren(el(
        'form', { onsubmit: guard(button, error, submit) },
        el('div', {}, cart.map((line, i) => {
          const r = lines[i];
          const update = (qty) => { line.qty = qty; saveCart(); render(); };
          return el(
            'div', { class: 'cart-line' },
            el('div', {}, el('strong', {}, r?.item.name ?? 'No longer on the menu'), r?.choices.length ? el('div', { class: 'muted' }, r.choices.map((c) => c.name).join(', ')) : null,
              !r || r.item.sold_out ? el('div', { class: 'error-text' }, 'Sold out here') : null),
            el('span', { class: 'price num' }, r ? money(r.unit * line.qty) : ''),
            !r || r.item.sold_out
              ? el('button', { class: 'link-button', type: 'button', onclick: () => update(0) }, 'Remove')
              : stepper(line.qty, update, { min: 0, label: `Quantity of ${r.item.name}` }),
          );
        })),
        el('p', {}, 'Pick up from ', el('strong', {}, b?.area ?? ''), b?.is_open ? ` · about ${b.wait_minutes} min` : ''),
        data.slots.length ? el(
          'fieldset', {}, el('legend', {}, 'Pickup time'),
          el('div', { class: 'choice-grid' }, choice('slot', '', pickupAt, 'As soon as possible', false, (v) => { pickupAt = v; }),
            data.slots.map((s) => choice('slot', s.start, pickupAt, `${time(s.start)}${s.full ? ' · full' : ''}`, s.full, (v) => { pickupAt = v; }))),
        ) : null,
        data.rewards.length && drinks.length ? el(
          'fieldset', {}, el('legend', {}, 'Use a reward'),
          el('div', { class: 'choice-grid' }, choice('reward', '', rewardId, 'Not now', false, (v) => { rewardId = v; render(); }),
            data.rewards.map((r) => choice('reward', String(r.id), rewardId, r.title, false, (v) => { rewardId = v; render(); }))),
        ) : null,
        el('div', { class: 'line-row' }, el('span', {}, 'Subtotal'), el('span', { class: 'num' }, money(subtotal))),
        discount ? el('div', { class: 'line-row' }, el('span', {}, 'Free drink'), el('span', { class: 'num' }, `−${money(discount)}`)) : null,
        tax ? el('div', { class: 'line-row' }, el('span', {}, 'Tax'), el('span', { class: 'num' }, money(tax))) : null,
        el('div', { class: 'line-row total' }, el('span', {}, 'Pay at pickup'), el('span', { class: 'num' }, money(subtotal - discount + tax))),
        el('p', { class: 'muted' }, 'Pay by cash, card or QR when you collect your order.'),
        blocked ? el('p', { class: 'error-text' }, blocked) : null, error, button,
      ));
    };

    const submit = async () => {
      if (!isSignedIn()) {
        if (!(await signIn())) return;
        data = await checkoutData();
        render();
        return;
      }
      const request = {
        branch_id: Number(branchSelect.value), channel: 'web', pickup_at: pickupAt || null, reward_id: rewardId ? Number(rewardId) : null,
        lines: cart.map(({ item_id, choice_ids, qty }) => ({ item_id, choice_ids, qty })),
      };
      const fingerprint = JSON.stringify(request);
      if (orderKey?.fingerprint !== fingerprint) orderKey = { fingerprint, key: Array.from(crypto.getRandomValues(new Uint8Array(16)), (x) => x.toString(16).padStart(2, '0')).join('') };
      try {
        const { order } = await api('/orders', { method: 'POST', headers: { 'Idempotency-Key': orderKey.key }, body: request });
        cart = [];
        saveCart();
        location.assign(new URL(order.tracking_url).pathname);
      } catch (failure) {
        if (!(failure instanceof ApiError)) throw failure;
        if (['SLOT_FULL', 'SOLD_OUT', 'BRANCH_CLOSED', 'ORDERING_PAUSED', 'REWARD_UNAVAILABLE', 'UNAUTHENTICATED'].includes(failure.code)) {
          if (failure.code === 'SLOT_FULL') pickupAt = '';
          if (failure.code === 'REWARD_UNAVAILABLE') rewardId = '';
          await loadMenu();
          await reload();
          render();
        }
        throw failure;
      }
    };

    render();
    try {
      await reload();
      render();
    } catch (failure) {
      error.textContent = failure.message;
    }
  });
}

async function subscribe(itemId) {
  const item = items().get(itemId);
  await sheet(`Subscribe to ${item.name}`, (body, close) => {
    const error = errorLine();
    const button = el('button', { class: 'btn btn-primary', type: 'submit' }, 'Start subscription');
    body.append(el(
      'form', { onsubmit: guard(button, error, async () => {
        if (!(await signIn())) return;
        await api('/me/subscriptions', { method: 'POST', body: { item_id: itemId, branch_id: Number(branchSelect.value) } });
        close();
        location.assign('/account');
      }) },
      el('p', {}, `One bag every two weeks, ready to pick up at ${branch()?.area}. Pay at pickup. Cancel any time in your account.`), error, button,
    ));
  });
}

document.addEventListener('click', (event) => {
  const add = event.target.closest('[data-add]');
  const sub = event.target.closest('[data-subscribe]');
  if (add) openItem(items().get(Number(add.dataset.add)));
  if (sub) subscribe(Number(sub.dataset.subscribe));
});
cartBar.addEventListener('click', openCart);
branchSelect.addEventListener('change', () => {
  store.set(BRANCH, branchSelect.value);
  loadMenu().catch((e) => toast(e.message));
});

const saved = store.get(BRANCH);
if ([...branchSelect.options].some((o) => o.value === String(saved))) branchSelect.value = saved;
const refresh = () => Promise.all([loadBranches(), loadMenu()]).catch((e) => toast(e.message));
await refresh();
live({}, (what) => {
  if (what === 'branches') loadBranches().catch(() => {});
  else refresh();
});
