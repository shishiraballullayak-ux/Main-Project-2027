const STATUSES = ['INITIATED', 'PENDING', 'APPROVED', 'REJECTED'];
const EXTRA = 'EXTRA WORK';
const SECTIONS = ['Applications', 'Venues', 'Customers', 'States'];
const DELIVERY = {
  queued: 'sent to your SMS phone',
  failed: 'automatic SMS failed, send it manually',
  manual: 'not sent automatically, send it manually',
};

const $ = (selector, root = document) => root.querySelector(selector);

let token = sessionStorage.getItem('adminToken');
let applications = [];
let venues = [];
let customers = [];
let states = [];
let stateAccess = [];
let smsConfigured = false;
let filter = 'ALL';
let section = 'Applications';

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
    ({ venues } = await api('/venues'));
    ({ customers } = await api('/customers'));
    ({ states: stateAccess } = await api('/states'));
    if (!states.length) ({ states } = await (await fetch('districts.json')).json());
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

/** Resolves with the form data, or null when cancelled. */
function ask(dialog, who, defaults = {}) {
  const form = $('form', dialog);
  form.reset();
  for (const [name, value] of Object.entries(defaults)) {
    if (value && form.elements[name]) form.elements[name].value = value;
  }
  if (who) $('.who', dialog).textContent = who;
  dialog.returnValue = 'cancel';
  dialog.showModal();
  return new Promise((resolve) => {
    dialog.addEventListener(
      'close',
      () => resolve(dialog.returnValue === 'ok' ? new FormData(form) : null),
      { once: true },
    );
  });
}

const who = (a, booking = a) =>
  `${a.name} · ${a.phoneNumber} · ${formatDate(booking.verificationDate)}`;

/** Runs an admin action, reloads, and offers the message it prepared. */
async function act(button, path, body = {}) {
  button.disabled = true;
  try {
    const result = await api(path, body);
    await load();
    if (result.application) showMessage(result.application);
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
  const path = `/applications/${application._id}/initiate`;
  // Time, venue and documents come with the automatically booked slot.
  if (application.sessions?.length) return act(button, path);
  // The last venue, time and documents are offered again for the next worker.
  const saved = JSON.parse(localStorage.getItem('slotDetails') || '{}');
  const data = await ask($('#slot-dialog'), who(application), {
    venue: application.venue || saved.venue,
    time: application.time || saved.time,
    documents: application.documents || saved.documents,
  });
  if (!data) return;
  const values = Object.fromEntries(data);
  localStorage.setItem('slotDetails', JSON.stringify(values));
  await act(button, path, values);
}

async function reject(button, application, path, booking) {
  const data = await ask($('#reject-dialog'), who(application, booking));
  if (data) await act(button, path, Object.fromEntries(data));
}

async function approve(button, application, path, booking) {
  const dialog = $('#approve-dialog');
  $('.works', dialog).replaceChildren(
    ...booking.workTypes.map((work) =>
      el(
        'label',
        {},
        el('input', {
          type: 'checkbox',
          name: 'passed',
          value: work,
          defaultChecked: true,
        }),
        work,
      ),
    ),
  );
  const data = await ask(dialog, who(application, booking));
  if (data) await act(button, path, { passed: data.getAll('passed') });
}

/** Books a new automatic slot on a date the admin picks. */
async function reschedule(button, application, path, booking) {
  // The booked venue decides the district; older applications have none.
  const place = venues.find((v) => v._id === booking.venueId) || application;
  const query = new URLSearchParams({
    state: place.state,
    district: place.district,
    works: booking.workTypes.length,
  });
  let slots;
  try {
    slots = await (await fetch(`/api/worker/slots?${query}`)).json();
  } catch {
    slots = { message: 'Could not load open dates. Please retry.' };
  }
  const open = (slots.dates || []).filter((d) => d.available);
  if (!open.length) {
    $('#notice').textContent =
      slots.message || 'No open dates. Check the venues in this district.';
    return;
  }
  const dialog = $('#date-dialog');
  $('select', dialog).replaceChildren(
    ...open.map((d) =>
      el('option', { value: d.date, textContent: formatDate(d.date) }),
    ),
  );
  const data = await ask(dialog, who(application, booking));
  if (data) await act(button, path, { date: data.get('date') });
}

const line = (label, value) =>
  value &&
  el('p', {}, el('span', { className: 'muted', textContent: `${label}: ` }), value);

const badge = (status, text = status) =>
  el('span', { className: `badge ${status}`, textContent: text });

const schedule = (booking) =>
  (booking.sessions || []).map((s) =>
    line(s.workType, `${s.start} - ${s.end}`),
  );

const ACCOUNT_LABELS = { held: 'ON HOLD', suspended: 'SUSPENDED' };

/** Hold, suspend, restore and delete, for a worker or a customer. */
function accountButtons(path, account) {
  const status = account.accountStatus || 'active';
  const name = account.name || account.phoneNumber;
  const set = (label, action, question) =>
    actionButton(
      label,
      (b) => confirm(question) && act(b, `${path}/account`, { action }),
      'secondary',
    );
  return [
    status !== 'held' &&
      set('Hold', 'hold', `Hold ${name}? They can view but not change anything.`),
    status !== 'suspended' &&
      set('Suspend', 'suspend', `Suspend ${name}? They cannot use the account.`),
    status !== 'active' && set('Restore', 'restore', `Restore ${name}?`),
    actionButton(
      'Delete',
      (b) =>
        confirm(`Permanently delete ${name}? This cannot be undone.`) &&
        act(b, `${path}/delete`),
      'danger',
    ),
  ];
}

function extraWork(a) {
  const request = a.workRequest;
  if (!request) return null;
  const path = `/applications/${a._id}/work-request`;
  return el(
    'div',
    {},
    el('p', {}, el('strong', { textContent: 'Request for more work ' }), badge(request.status)),
    line('Work', request.workTypes.join(', ')),
    line('Verification', formatDate(request.verificationDate)),
    ...schedule(request),
    line('Venue', request.venue),
    el(
      'div',
      { className: 'actions' },
      request.status === 'INITIATED' &&
        actionButton('Send confirmation', (b) => act(b, `${path}/initiate`)),
      request.status === 'PENDING' &&
        actionButton('Approve extra work', (b) =>
          approve(b, a, `${path}/approve`, request),
        ),
      actionButton(
        'New date',
        (b) => reschedule(b, a, `${path}/reschedule`, request),
        'secondary',
      ),
      actionButton(
        'Reject extra work',
        (b) => reject(b, a, `${path}/reject`, request),
        'danger',
      ),
    ),
  );
}

function card(a) {
  const open = a.status === 'INITIATED' || a.status === 'PENDING';
  const path = `/applications/${a._id}`;

  return el(
    'article',
    {},
    el(
      'div',
      { className: 'title' },
      el('strong', { textContent: a.name }),
      ACCOUNT_LABELS[a.accountStatus] &&
        badge(a.accountStatus, ACCOUNT_LABELS[a.accountStatus]),
      badge(a.status),
    ),
    line('Application', a.applicationNumber),
    line('Mobile', a.phoneNumber),
    line('Email', a.email),
    line('Age', String(a.age)),
    line('District', `${a.district}, ${a.state}`),
    line('PIN code', a.pinCode),
    line(a.status === 'APPROVED' ? 'Verified work' : 'Work', a.workTypes.join(', ')),
    line('Not passed', (a.failedWorks || []).join(', ')),
    line(
      'Verification',
      formatDate(a.verificationDate) +
        (a.sessions?.length ? '' : `, slot ${a.slotNumber}`),
    ),
    ...schedule(a),
    line('Venue', a.venue),
    !a.sessions?.length && line('Time', a.time),
    line('Documents', a.documents),
    line('Rejection reason', a.rejectionReason),
    a.lastMessage && line('Last message', DELIVERY[a.lastMessage.delivery]),
    el(
      'div',
      { className: 'actions' },
      a.status === 'INITIATED' &&
        actionButton('Send confirmation', (b) => initiate(b, a)),
      a.status === 'PENDING' &&
        actionButton('Approve', (b) => approve(b, a, `${path}/approve`, a)),
      a.status === 'PENDING' &&
        actionButton('Send updated confirmation', (b) => initiate(b, a), 'secondary'),
      open &&
        actionButton(
          'New date',
          (b) => reschedule(b, a, `${path}/reschedule`, a),
          'secondary',
        ),
      open &&
        actionButton('Reject', (b) => reject(b, a, `${path}/reject`, a), 'danger'),
      a.lastMessage &&
        actionButton('View message', () => showMessage(a), 'secondary'),
      a.lastMessage &&
        smsConfigured &&
        actionButton('Resend SMS', (b) => act(b, `${path}/resend`), 'secondary'),
    ),
    extraWork(a),
    el('div', { className: 'actions' }, ...accountButtons(path, a).filter(Boolean)),
  );
}

function tabs(container, labels, selected, onSelect) {
  $(container).replaceChildren(
    ...labels.map(([value, label]) =>
      actionButton(label, () => onSelect(value), value === selected ? '' : 'secondary'),
    ),
  );
}

const inFilter = (a, value) =>
  value === 'ALL' ||
  (value === EXTRA ? Boolean(a.workRequest) : a.status === value);

function fill(container, items, empty) {
  $(container).replaceChildren(
    ...(items.length
      ? items
      : [el('p', { className: 'muted', textContent: empty })]),
  );
}

function renderApplications() {
  tabs(
    '#tabs',
    ['ALL', ...STATUSES, EXTRA].map((value) => [
      value,
      `${value} (${applications.filter((a) => inFilter(a, value)).length})`,
    ]),
    filter,
    (value) => {
      filter = value;
      render();
    },
  );

  const query = $('#search').value.trim().toLowerCase();
  const date = $('#date').value;
  const shown = applications.filter(
    (a) =>
      inFilter(a, filter) &&
      (!date || a.verificationDate === date || a.workRequest?.verificationDate === date) &&
      [a.name, a.phoneNumber, a.applicationNumber, a.district]
        .join(' ')
        .toLowerCase()
        .includes(query),
  );
  fill('#list', shown.map(card), 'No applications.');
}

const option = (value) => el('option', { value, textContent: value });

function showDistricts(form) {
  const state = states.find((s) => s.name === form.elements.state.value);
  form.elements.district.replaceChildren(
    ...(state?.districts || []).map((d) => option(d.name)),
  );
}

async function editVenue(button, venue) {
  const dialog = $('#venue-dialog');
  const form = $('form', dialog);
  const { state, district } = form.elements;
  $('h2', dialog).textContent = venue ? 'Edit venue' : 'Add venue';
  state.replaceChildren(
    ...(venue ? [option(venue.state)] : enabledFirst(states).map((s) => option(s.name))),
  );
  if (venue) district.replaceChildren(option(venue.district));
  else showDistricts(form);
  state.disabled = district.disabled = Boolean(venue);

  // ask() resets the form to its first state, so list that state's districts.
  const opened = ask(dialog, null, venue || {});
  if (!venue) showDistricts(form);
  const data = await opened;
  if (!data) return;
  await act(
    button,
    venue ? `/venues/${venue._id}` : '/venues',
    Object.fromEntries(data),
  );
}

function venueCard(venue) {
  return el(
    'article',
    {},
    el('div', { className: 'title' }, el('strong', { textContent: venue.name })),
    line('District', `${venue.district}, ${venue.state}`),
    line('Address', `${venue.address} - ${venue.pinCode}`),
    line('Documents', venue.documents),
    el(
      'div',
      { className: 'actions' },
      actionButton('Edit', (b) => editVenue(b, venue), 'secondary'),
      actionButton(
        'Delete',
        (b) =>
          confirm(`Delete ${venue.name}?`) &&
          act(b, `/venues/${venue._id}/delete`),
        'danger',
      ),
    ),
  );
}

function customerCard(c) {
  return el(
    'article',
    {},
    el(
      'div',
      { className: 'title' },
      el('strong', { textContent: c.name || '(profile not set up)' }),
      ACCOUNT_LABELS[c.accountStatus] &&
        badge(c.accountStatus, ACCOUNT_LABELS[c.accountStatus]),
    ),
    line('Account', c.accountNumber),
    line('Mobile', c.phoneNumber),
    line('District', c.district && `${c.district}, ${c.state}`),
    el(
      'div',
      { className: 'actions' },
      ...accountButtons(`/customers/${c._id}`, c).filter(Boolean),
    ),
  );
}

function render() {
  tabs(
    '#sections',
    SECTIONS.map((name) => [name, name]),
    section,
    (value) => {
      section = value;
      render();
    },
  );
  for (const name of SECTIONS) {
    $(`#${name.toLowerCase()}-view`).hidden = name !== section;
  }
  renderApplications();
  fill('#venue-list', venues.map(venueCard), 'No venues yet. Booking is closed everywhere.');

  const query = $('#customer-search').value.trim().toLowerCase();
  const shown = customers.filter((c) =>
    [c.name, c.phoneNumber, c.accountNumber]
      .join(' ')
      .toLowerCase()
      .includes(query),
  );
  fill('#customer-list', shown.map(customerCard), 'No customers.');

  const stateQuery = $('#state-search').value.trim().toLowerCase();
  fill(
    '#state-list',
    enabledFirst(stateAccess)
      .filter((s) => s.name.toLowerCase().includes(stateQuery))
      .map(stateCard),
    'No states.',
  );
}

const enabledFirst = (list) => {
  const enabled = new Set(stateAccess.filter((s) => s.enabled).map((s) => s.name));
  return [...list].sort((a, b) => enabled.has(b.name) - enabled.has(a.name));
};

function stateCard({ name, enabled }) {
  const count = (list) => list.filter((item) => item.state === name).length;
  const accounts = `workers: ${count(applications)}, customers: ${count(customers)}`;
  const question = enabled
    ? `Disable ${name}? Its accounts (${accounts}) will be blocked until you enable it again.`
    : `Enable ${name}? Workers and customers there can register and sign in.`;
  return el(
    'article',
    {},
    el(
      'div',
      { className: 'title' },
      el('strong', { textContent: name }),
      badge(enabled ? 'APPROVED' : 'REJECTED', enabled ? 'ENABLED' : 'DISABLED'),
    ),
    line('Accounts', accounts),
    el(
      'div',
      { className: 'actions' },
      actionButton(
        enabled ? 'Disable' : 'Enable',
        (b) => confirm(question) && act(b, '/states', { name, enabled: !enabled }),
        enabled ? 'danger' : '',
      ),
    ),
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
$('#customer-search').addEventListener('input', render);
$('#state-search').addEventListener('input', render);
$('#add-venue').addEventListener('click', (event) => editVenue(event.target));
$('#venue-dialog select[name="state"]').addEventListener('change', (event) =>
  showDistricts(event.target.form),
);

if (token) load();
else showLogin();
