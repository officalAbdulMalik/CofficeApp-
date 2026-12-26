// Small helpers for the owner panel. Every form also works as a plain form post.

document.addEventListener('change', (event) => {
  if (event.target.matches('[data-autosubmit]')) event.target.form.requestSubmit();
});

document.addEventListener('submit', (event) => {
  const text = event.submitter?.dataset.confirm ?? event.target.dataset.confirm;
  if (text && !window.confirm(text)) {
    event.preventDefault();
    return;
  }
  // WhatsApp opens in a new tab; reload here so the order moves to "On the way".
  if (event.target.matches('[data-refresh]')) setTimeout(() => window.location.reload(), 1200);
});

const dialog = document.querySelector('#shift-dialog');
document.querySelectorAll('[data-shift]').forEach((button) => {
  button.addEventListener('click', () => {
    const form = dialog.querySelector('form');
    dialog.querySelector('h2').textContent = `${button.dataset.name} · ${button.dataset.day}`;
    form.elements.user_id.value = button.dataset.user;
    form.elements.date.value = button.dataset.date;
    form.elements.starts.value = button.dataset.starts || '07:00';
    form.elements.ends.value = button.dataset.ends || '15:00';
    dialog.showModal();
  });
});
dialog?.querySelector('[data-close]').addEventListener('click', () => dialog.close());
