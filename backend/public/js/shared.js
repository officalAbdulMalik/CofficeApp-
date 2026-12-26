import { formatMoney } from '/js/money.js';

// Helpers shared by the ordering, account and tracking pages.

const { currency, countryCode } = document.body.dataset;
export const money = (minor) => formatMoney(minor, currency);

/** Storage that also works where the browser blocks it (private windows). */
const memory = new Map();
export const store = {
  get(key) {
    try {
      return JSON.parse(localStorage.getItem(key));
    } catch {
      return memory.get(key) ?? null;
    }
  },
  set(key, value) {
    memory.set(key, value);
    try {
      if (value === null) localStorage.removeItem(key);
      else localStorage.setItem(key, JSON.stringify(value));
    } catch { /* kept in memory for this visit */ }
  },
};

const TOKEN = 'brewline.token';
export const isSignedIn = () => Boolean(store.get(TOKEN));

export class ApiError extends Error {
  constructor(status, error) {
    super(error?.message ?? 'We can’t reach the café right now. Check your connection and try again.');
    this.status = status;
    this.code = error?.code ?? 'OFFLINE';
    this.fields = error?.fields ?? {};
  }
}

export async function api(path, { method = 'GET', body, headers = {} } = {}) {
  const token = store.get(TOKEN);
  let response;
  try {
    response = await fetch(`/api/v1${path}`, {
      method,
      headers: {
        ...(body ? { 'Content-Type': 'application/json' } : {}),
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...headers,
      },
      body: body ? JSON.stringify(body) : undefined,
    });
  } catch {
    throw new ApiError(0);
  }
  if (response.status === 204) return null;
  const data = await response.json().catch(() => null);
  if (!response.ok) {
    if (response.status === 401) store.set(TOKEN, null);
    throw new ApiError(response.status, data?.error);
  }
  return data;
}

/** Builds an element: el('p', { class: 'muted', onclick }, 'text', child). Text is always escaped. */
export function el(tag, props = {}, ...children) {
  const node = document.createElement(tag);
  for (const [key, value] of Object.entries(props)) {
    if (value === undefined || value === null || value === false) continue;
    if (key.startsWith('on')) node.addEventListener(key.slice(2), value);
    else if (['value', 'checked', 'disabled', 'required'].includes(key)) node[key] = value;
    else node.setAttribute(key, value === true ? '' : value);
  }
  node.append(...children.flat().filter((c) => c !== null && c !== undefined && c !== false));
  return node;
}

export const field = (label, input) => el('div', { class: 'field' }, el('label', { for: input.id }, label), input);

let toastTimer;
export function toast(text) {
  const box = document.querySelector('#toast');
  box.textContent = text;
  box.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { box.hidden = true; }, 3500);
}

/** Opens a dialog; the returned promise ends when it closes, with whatever `close(value)` gave. */
export function sheet(title, build) {
  return new Promise((resolve) => {
    let result = null;
    const close = (value = null) => {
      result = value;
      dialog.close();
    };
    const body = el('div', { class: 'body' });
    const dialog = el(
      'dialog', { class: 'sheet', 'aria-labelledby': 'sheet-title' },
      el('div', { class: 'sheet-head' }, el('h2', { id: 'sheet-title' }, title), el('button', { class: 'close', type: 'button', 'aria-label': 'Close', onclick: () => close() }, '×')),
      body,
    );
    dialog.addEventListener('close', () => {
      dialog.remove();
      resolve(result);
    });
    document.body.append(dialog);
    const setTitle = (text) => { dialog.querySelector('h2').textContent = text; };
    build(body, close, setTitle);
    dialog.showModal();
  });
}

/** Runs an async form or button action with a disabled state and an error line. */
export function guard(button, errorBox, run) {
  return async (event) => {
    event?.preventDefault();
    errorBox.textContent = '';
    button.disabled = true;
    try {
      await run();
    } catch (error) {
      if (!(error instanceof ApiError)) console.error(error);
      errorBox.textContent = error instanceof ApiError ? error.message : 'Something went wrong. Please try again.';
    } finally {
      button.disabled = false;
    }
  };
}

export const errorLine = () => el('p', { class: 'error-text', role: 'alert' });

/** Phone → code → name. Resolves true once a customer is signed in. */
export async function signIn() {
  if (isSignedIn()) return true;
  return Boolean(await sheet('Sign in', (body, close, setTitle) => {
    const phoneStep = () => {
      const phone = el('input', { id: 'signin-phone', type: 'tel', autocomplete: 'tel', required: true, placeholder: `${countryCode} …` });
      const error = errorLine();
      const button = el('button', { class: 'btn btn-primary', type: 'submit' }, 'Send code');
      body.replaceChildren(el(
        'form', { onsubmit: guard(button, error, async () => { await api('/auth/otp/request', { method: 'POST', body: { phone: phone.value } }); codeStep(phone.value); }) },
        el('p', { class: 'muted' }, 'We text you a code. No password needed, and your stamps stay with your number.'), field('Phone number', phone), error, button,
      ));
      phone.focus();
    };
    const codeStep = (phone) => {
      setTitle('Enter your code');
      const code = el('input', { id: 'signin-code', inputmode: 'numeric', autocomplete: 'one-time-code', maxlength: 4, required: true });
      const error = errorLine();
      const button = el('button', { class: 'btn btn-primary', type: 'submit' }, 'Sign in');
      body.replaceChildren(el(
        'form', { onsubmit: guard(button, error, async () => {
          const result = await api('/auth/otp/verify', { method: 'POST', body: { phone, code: code.value } });
          store.set(TOKEN, result.token);
          if (result.user.role !== 'customer') {
            await signOut();
            throw new ApiError(403, { message: 'This is a staff number. Staff sign in through the app.' });
          }
          if (result.is_new) nameStep();
          else close(true);
        }) },
        el('p', { class: 'muted' }, `Sent to ${phone}`), field('4-digit code', code), error, button,
        el('button', { class: 'link-button', type: 'button', onclick: phoneStep }, 'Use another number'),
      ));
      code.focus();
    };
    const nameStep = () => {
      setTitle('What should we call you?');
      const name = el('input', { id: 'signin-name', autocomplete: 'given-name', maxlength: 80, required: true });
      const invite = el('input', { id: 'signin-invite', maxlength: 12, autocomplete: 'off' });
      const error = errorLine();
      const button = el('button', { class: 'btn btn-primary', type: 'submit' }, 'Continue');
      body.replaceChildren(el(
        'form', { onsubmit: guard(button, error, async () => {
          await api('/me', { method: 'PATCH', body: { name: name.value, ...(invite.value.trim() ? { referral_code: invite.value } : {}) } });
          close(true);
        }) },
        field('Name for your cup', name), field('Friend’s invite code (optional)', invite), error, button,
      ));
      name.focus();
    };
    phoneStep();
  }));
}

export async function signOut() {
  await api('/auth/logout', { method: 'POST' }).catch(() => {});
  store.set(TOKEN, null);
}

/**
 * Calls `onChange(what)` when the server says something changed. If the live
 * connection drops, checks every 5 seconds until it is back.
 */
export function live(hello, onChange) {
  let wait = 1000;
  let polling = null;
  const poll = (on) => {
    clearInterval(polling);
    polling = on ? setInterval(() => { if (!document.hidden) onChange('poll'); }, 5000) : null;
  };
  const connect = () => {
    const socket = new WebSocket(`${location.protocol === 'https:' ? 'wss' : 'ws'}://${location.host}/api/v1/realtime`);
    socket.addEventListener('open', () => socket.send(JSON.stringify(hello)));
    socket.addEventListener('message', (event) => {
      const { changed } = JSON.parse(event.data);
      if (changed === 'connected') {
        poll(false);
        if (wait > 1000) onChange('poll'); // catch up on what was missed
        wait = 1000;
      } else onChange(changed);
    });
    socket.addEventListener('close', () => {
      if (!polling) poll(true);
      wait = Math.min(wait * 2, 30000);
      setTimeout(connect, wait);
    });
  };
  connect();
}
