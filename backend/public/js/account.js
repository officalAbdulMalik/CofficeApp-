import { api, el, errorLine, field, guard, isSignedIn, money, sheet, signIn, signOut, toast } from '/js/shared.js';

const page = document.querySelector('#account');
const day = (iso) => new Date(iso).toLocaleDateString([], { day: 'numeric', month: 'short', year: 'numeric' });
const STATUS = { new: 'Order received', making: 'Being made', ready: 'Ready on the shelf', picked_up: 'Picked up', cancelled: 'Cancelled' };

async function render() {
  page.setAttribute('aria-busy', 'false');
  if (!isSignedIn()) {
    page.replaceChildren(
      el('h1', {}, 'Your account'),
      el('section', { class: 'card' }, el('h2', {}, 'Sign in to see your orders and stamps'), el('p', { class: 'muted' }, 'Use the same phone number as in the app.'),
        el('div', { class: 'actions' }, el('button', { class: 'btn btn-primary', type: 'button', onclick: async () => { if (await signIn()) load(); } }, 'Sign in'))),
    );
    return;
  }
  const [{ user }, rewards, { orders }, { subscriptions }] = await Promise.all([api('/me'), api('/me/rewards'), api('/orders'), api('/me/subscriptions')]);
  page.replaceChildren(
    el('h1', {}, user.name ? `Hi ${user.name}` : 'Your account'),
    el('section', { class: 'card' },
      el('h2', {}, `${rewards.stamps} of ${rewards.goal} stamps`),
      el('p', { class: 'muted' }, 'One stamp for every drink. Ten stamps make a free drink.'),
      rewards.rewards.map((r) => el('p', {}, el('strong', {}, r.title), r.expires_at ? ` · use it by ${day(r.expires_at)}` : '')),
      rewards.referral_code ? el('p', { class: 'muted' }, 'Your invite code is ', el('strong', {}, rewards.referral_code), '. You and your friend get 2 stamps each after their first order.') : null),
    el('section', { class: 'card' }, el('h2', {}, 'Orders'),
      orders.length === 0 ? el('p', { class: 'muted' }, 'No orders yet. ', el('a', { href: '/#menu' }, 'See the menu')) : null,
      orders.map((o) => el('div', { class: 'order-row' },
        el('div', {}, el('strong', {}, o.code), ` · ${STATUS[o.status]}`, el('div', { class: 'muted' }, `${day(o.placed_at)} · ${o.lines.map((l) => l.name).join(', ')} · ${money(o.total)}`)),
        el('a', { class: 'btn btn-secondary btn-sm', href: new URL(['picked_up', 'cancelled'].includes(o.status) ? o.receipt_url : o.tracking_url).pathname }, ['picked_up', 'cancelled'].includes(o.status) ? 'Receipt' : 'Track')))),
    subscriptions.length ? el('section', { class: 'card' }, el('h2', {}, 'Beans every two weeks'),
      subscriptions.map((s) => {
        const error = errorLine();
        const button = el('button', { class: 'btn btn-secondary btn-sm', type: 'button' }, 'Cancel');
        button.addEventListener('click', guard(button, error, async () => {
          await api(`/me/subscriptions/${s.id}`, { method: 'DELETE' });
          toast('Subscription cancelled');
          await load();
        }));
        return el('div', { class: 'order-row' }, el('div', {}, el('strong', {}, s.name), el('div', { class: 'muted' }, `${money(s.price)} · ${s.branch} · next bag ${day(s.next_at)}`), error), button);
      })) : null,
    el('section', { class: 'card' }, el('h2', {}, 'Your details'), el('p', { class: 'muted' }, user.phone),
      el('div', { class: 'actions' },
        el('button', { class: 'btn btn-secondary btn-sm', type: 'button', onclick: () => editDetails(user) }, 'Edit details'),
        el('button', { class: 'btn btn-secondary btn-sm', type: 'button', onclick: askHelp }, 'Get help'),
        el('button', { class: 'btn btn-secondary btn-sm', type: 'button', onclick: async () => { await signOut(); load(); } }, 'Sign out'),
        el('button', { class: 'btn btn-secondary btn-sm', type: 'button', onclick: removeAccount }, 'Delete account'))),
  );
}

async function editDetails(user) {
  await sheet('Edit details', (body, close) => {
    const name = el('input', { id: 'd-name', value: user.name, maxlength: 80, required: true, autocomplete: 'given-name' });
    const birthday = el('input', { id: 'd-birthday', type: 'date', value: user.birthday ?? '' });
    const error = errorLine();
    const button = el('button', { class: 'btn btn-primary', type: 'submit' }, 'Save');
    body.append(el('form', { onsubmit: guard(button, error, async () => {
      await api('/me', { method: 'PATCH', body: { name: name.value, birthday: birthday.value || null } });
      close();
      await load();
    }) }, field('Name', name), field('Birthday, for a free drink (optional)', birthday), error, button));
  });
}

async function askHelp() {
  await sheet('How can we help?', (body, close) => {
    const message = el('textarea', { id: 'h-message', maxlength: 1000, required: true });
    const error = errorLine();
    const button = el('button', { class: 'btn btn-primary', type: 'submit' }, 'Send');
    body.append(el('form', { onsubmit: guard(button, error, async () => {
      await api('/me/support', { method: 'POST', body: { message: message.value } });
      close();
      toast('Sent. The café will call you back.');
    }) }, field('Message', message), error, button));
  });
}

async function removeAccount() {
  await sheet('Delete your account?', (body, close) => {
    const error = errorLine();
    const button = el('button', { class: 'btn btn-danger', type: 'button' }, 'Delete account');
    button.addEventListener('click', guard(button, error, async () => {
      await api('/me', { method: 'DELETE', body: { confirm: true } });
      await signOut();
      close();
      await load();
      toast('Your account is deleted');
    }));
    body.append(el('p', {}, 'Your stamps, rewards and sign-in go right away. This can’t be undone.'), error, button,
      el('button', { class: 'btn btn-secondary', type: 'button', onclick: () => close() }, 'Keep my account'));
  });
}

async function load() {
  try {
    await render();
  } catch (error) {
    if (!isSignedIn()) return render();
    page.replaceChildren(el('h1', {}, 'Your account'), el('p', {}, error.message), el('button', { class: 'btn btn-secondary', type: 'button', onclick: load }, 'Try again'));
  }
}

load();
