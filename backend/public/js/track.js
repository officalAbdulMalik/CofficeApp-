import { live } from '/js/shared.js';

const main = document.querySelector('[data-order]');
const isDone = () => ['picked_up', 'cancelled'].includes(document.querySelector('[data-order]').dataset.status);

async function refresh() {
  if (isDone()) return;
  const response = await fetch(location.href).catch(() => null);
  if (!response?.ok) return;
  const page = new DOMParser().parseFromString(await response.text(), 'text/html').querySelector('[data-order]');
  if (page) document.querySelector('[data-order]').replaceWith(page);
}

if (!isDone()) live({ order: main.dataset.order }, (what) => { if (what === 'orders' || what === 'poll') refresh(); });
