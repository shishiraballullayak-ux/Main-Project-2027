const STATUSES = ['INITIATED', 'PENDING', 'APPROVED', 'REJECTED'];
const DELIVERY = {
  queued: 'sent to your SMS phone',
  failed: 'automatic SMS failed, send it manually',
  manual: 'not sent automatically, send it manually',
};

const $ = (selector, root = document) => root.querySelector(selector);

let token = sessionStorage.getItem('adminToken');
let applications = [];
let smsConfigured = false;
let filter = 'ALL';

// Applicant input is only ever set as text, never parsed as HTML.
function el(tag, props = {}, ...children) {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...children.filter(Boolean));
  return node;
}

async function api(path, body) {
  const response = await fetch(`/api/admin${path}`, {
    method: body === undefined ? 'GET' : 'POST',
    headers: {
      ...(token && { authorization: `Bearer ${token}` }),
      ...(body !== undefined && { 'content-type': 'application/json' }),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (response.status === 204) return {};
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    if (data.error === 'admin_sign_in_required') showLogin();
    throw new Error(data.message || 'The request failed. Please retry.');
  }
  return data;
}

function showLogin() {
  token = null;
  sessionStorage.removeItem('adminToken');
  document.querySelectorAll('dialog[open]').forEach((dialog) => dialog.close());
  $('#dashboard').hidden = true;
  $('#login').hidden = false;
}

async function load() {
  $('#login').hidden = true;
  $('#dashboard').hidden = false;
  try {
    ({ applications, smsConfigured } = await api('/applications'));
    $('#notice').textContent = '';
  } catch (error) {
    $('#notice').textContent = error.message;
  }
  render();
}

function sendLinks(application) {
  const text = encodeURIComponent(application.lastMessage.text);
  const phone = application.phoneNumber;
  return [
    el('a', {
      className: 'button',
      href: `https://wa.me/${phone.slice(1)}?text=${text}`,
      target: '_blank',
      rel: 'noopener',
      textContent: 'WhatsApp',
    }),
    el('a', {
      className: 'button secondary',
      href: `sms:${phone}?body=${text}`,
      textContent: 'SMS app',
    }),
  ];
}

function showMessage(application) {
  const dialog = $('#message-dialog');
  const { delivery, text } = application.lastMessage;
  $('.hint', dialog).textContent =
    `To ${application.phoneNumber}: ${DELIVERY[delivery]}.`;
  $('pre', dialog).textContent = text;
  $('.send-links', dialog).replaceChildren(...sendLinks(application));
  dialog.showModal();
}

const formatDate = (date) => date.split('-').reverse().join('-');

/** Resolves with the form values, or null when cancelled. */
function ask(dialog, application, defaults = {}) {
  const form = $('form', dialog);
  form.reset();
  for (const [name, value] of Object.entries(defaults)) {
    if (value) form.elements[name].value = value;
  }
  $('.who', dialog).textContent =
    `${application.name} · ${application.phoneNumber} · ` +
    `${formatDate(application.verificationDate)}, slot ${application.slotNumber}`;
  dialog.returnValue = 'cancel';
  dialog.showModal();
  return new Promise((resolve) => {
    dialog.addEventListener(
      'close',
      () =>
        resolve(
          dialog.returnValue === 'ok'
            ? Object.fromEntries(new FormData(form))
            : null,
        ),
      { once: true },
    );
  });
}

async function act(button, application, action, body = {}) {
  button.disabled = true;
  try {
    const result = await api(`/applications/${application._id}/${action}`, body);
    await load();
    showMessage(result.application);
  } catch (error) {
    if (!token) return;
    await load();
    $('#notice').textContent = error.message;
  }
}

function actionButton(label, onClick, className = '') {
  const button = el('button', { textContent: label, className });
  button.addEventListener('click', () => onClick(button));
  return button;
}

async function initiate(button, application) {
  // The last venue, time and documents are offered again for the next worker.
  const saved = JSON.parse(localStorage.getItem('slotDetails') || '{}');
  const values = await ask($('#slot-dialog'), application, {
    venue: application.venue || saved.venue,
    time: application.time || saved.time,
    documents: application.documents || saved.documents,
  });
  if (!values) return;
  localStorage.setItem('slotDetails', JSON.stringify(values));
  await act(button, application, 'initiate', values);
}

async function reject(button, application) {
  const values = await ask($('#reject-dialog'), application);
  if (values) await act(button, application, 'reject', values);
}

async function approve(button, application) {
  const message = `Approve ${application.name} after successful verification?`;
  if (confirm(message)) await act(button, application, 'approve');
}

function card(a) {
  const open = a.status === 'INITIATED' || a.status === 'PENDING';
  const line = (label, value) =>
    value &&
    el('p', {}, el('span', { className: 'muted', textContent: `${label}: ` }), value);

  return el(
    'article',
    {},
    el(
      'div',
      { className: 'title' },
      el('strong', { textContent: a.name }),
      el('span', { className: `badge ${a.status}`, textContent: a.status }),
    ),
    line('Application', a.applicationNumber),
    line('Mobile', a.phoneNumber),
    line('Email', a.email),
    line('Age', String(a.age)),
    line('District', `${a.district}, ${a.state}`),
    line('Work', a.workTypes.join(', ')),
    line('Verification', `${formatDate(a.verificationDate)}, slot ${a.slotNumber}`),
    line('Venue', a.venue),
    line('Time', a.time),
    line('Documents', a.documents),
    line('Rejection reason', a.rejectionReason),
    a.lastMessage && line('Last message', DELIVERY[a.lastMessage.delivery]),
    el(
      'div',
      { className: 'actions' },
      a.status === 'INITIATED' &&
        actionButton('Initiate & send slot message', (b) => initiate(b, a)),
      a.status === 'PENDING' && actionButton('Approve', (b) => approve(b, a)),
      a.status === 'PENDING' &&
        actionButton('Change slot details', (b) => initiate(b, a), 'secondary'),
      open && actionButton('Reject', (b) => reject(b, a), 'danger'),
      a.lastMessage &&
        actionButton('View message', () => showMessage(a), 'secondary'),
      a.lastMessage &&
        smsConfigured &&
        actionButton('Resend SMS', (b) => act(b, a, 'resend'), 'secondary'),
    ),
  );
}

function render() {
  $('#tabs').replaceChildren(
    ...['ALL', ...STATUSES].map((status) => {
      const count =
        status === 'ALL'
          ? applications.length
          : applications.filter((a) => a.status === status).length;
      return actionButton(
        `${status} (${count})`,
        () => {
          filter = status;
          render();
        },
        status === filter ? '' : 'secondary',
      );
    }),
  );

  const query = $('#search').value.trim().toLowerCase();
  const date = $('#date').value;
  const shown = applications.filter(
    (a) =>
      (filter === 'ALL' || a.status === filter) &&
      (!date || a.verificationDate === date) &&
      [a.name, a.phoneNumber, a.applicationNumber, a.district]
        .join(' ')
        .toLowerCase()
        .includes(query),
  );
  $('#list').replaceChildren(
    ...(shown.length
      ? shown.map(card)
      : [el('p', { className: 'muted', textContent: 'No applications.' })]),
  );
}

$('#login').addEventListener('submit', async (event) => {
  event.preventDefault();
  const form = event.target;
  $('.error', form).textContent = '';
  try {
    ({ token } = await api('/login', Object.fromEntries(new FormData(form))));
    sessionStorage.setItem('adminToken', token);
    form.reset();
    await load();
  } catch (error) {
    $('.error', form).textContent = error.message;
  }
});

$('#logout').addEventListener('click', async () => {
  await api('/logout', {}).catch(() => {});
  showLogin();
});
$('#refresh').addEventListener('click', load);
$('#search').addEventListener('input', render);
$('#date').addEventListener('input', render);

if (token) load();
else showLogin();
