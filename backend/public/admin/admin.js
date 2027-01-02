const STATUSES = ['INITIATED', 'PENDING', 'APPROVED', 'REJECTED'];
const EXTRA = 'EXTRA WORK';
const SECTIONS = ['Overview', 'Applications', 'Venues', 'Customers', 'States'];
const DELIVERY = {
  queued: 'SMS sent',
  failed: 'Automatic SMS failed',
  manual: 'Not sent automatically',
};
const SECTION_COPY = {
  Overview: 'Your workforce operations at a glance.',
  Applications: 'Review worker submissions and manage verification.',
  Venues: 'Manage verification locations and venue requirements.',
  Customers: 'Review customer accounts and access.',
  States: 'Manage state availability across AgriHire.',
};
const ICON_PATHS = {
  workers: ['M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2', 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8', 'M20 8v6', 'M23 11h-6'],
  customers: ['M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2', 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8'],
  applications: ['M8 4h8l4 4v12H4V4h4Z', 'M14 4v5h5', 'M8 13h8', 'M8 17h8'],
  approved: ['M20 6 9 17l-5-5', 'M22 12a10 10 0 1 1-4-8'],
  pending: ['M12 8v4l3 2', 'M22 12a10 10 0 1 1-4-8'],
  rejected: ['M18 6 6 18', 'm6 6 12 12', 'M22 12a10 10 0 1 1-4-8'],
  venues: ['M3 21h18', 'M5 21V7l7-4 7 4v14', 'M9 10h.01', 'M15 10h.01', 'M9 14h.01', 'M15 14h.01', 'M10 21v-3h4v3'],
  states: ['M3 6.5 8.5 4 15 6l6-2v13.5L15 20l-6-2-6 2V6.5Z', 'M9 4v14', 'M15 6v14'],
  search: ['M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16Z', 'm21 21-4.35-4.35'],
  calendar: ['M8 2v4', 'M16 2v4', 'M3 10h18', 'M5 4h14a2 2 0 0 1 2 2v14H3V6a2 2 0 0 1 2-2Z'],
  pin: ['M20 10c0 5-8 12-8 12S4 15 4 10a8 8 0 1 1 16 0Z', 'M12 10a2.5 2.5 0 1 0 0-.01'],
  leaf: ['M20 4c-7.5 0-13 3.8-13 10a6 6 0 0 0 6 6c6.2 0 7-8.5 7-16Z', 'M4 21c2.5-5 6-8 11-11'],
  refresh: ['M20 7v5h-5', 'M4 17v-5h5', 'M5.6 9a7 7 0 0 1 11.6-2L20 12', 'm4 12 2.8 5a7 7 0 0 0 11.6-2'],
};

const $ = (selector, root = document) => root.querySelector(selector);
const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
const SVG_NS = 'http://www.w3.org/2000/svg';

let token = sessionStorage.getItem('adminToken');
let applications = [];
let venues = [];
let customers = [];
let states = [];
let stateAccess = [];
let smsConfigured = false;
let filter = 'ALL';
let section = 'Overview';
let toastTimer;

// Applicant-provided values are inserted as text, never parsed as HTML.
function el(tag, props = {}, ...children) {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...children.filter(Boolean));
  return node;
}

function icon(name, className = 'icon') {
  const svg = document.createElementNS(SVG_NS, 'svg');
  svg.setAttribute('viewBox', '0 0 24 24');
  svg.setAttribute('class', className);
  svg.setAttribute('aria-hidden', 'true');
  for (const data of ICON_PATHS[name] || []) {
    const path = document.createElementNS(SVG_NS, 'path');
    path.setAttribute('d', data);
    svg.append(path);
  }
  return svg;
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
  $$('dialog[open]').forEach((dialog) => dialog.close());
  $('#dashboard').hidden = true;
  $('#login').hidden = false;
}

function setNotice(message) {
  const notice = $('#notice');
  notice.textContent = message || '';
  notice.hidden = !message;
}

async function load() {
  $('#login').hidden = true;
  $('#dashboard').hidden = false;
  $('#loading-indicator').hidden = false;
  $('#dashboard').setAttribute('aria-busy', 'true');
  setNotice('');
  try {
    ({ applications, smsConfigured } = await api('/applications'));
    ({ venues } = await api('/venues'));
    ({ customers } = await api('/customers'));
    ({ states: stateAccess } = await api('/states'));
    if (!states.length) ({ states } = await (await fetch('districts.json')).json());
  } catch (error) {
    setNotice(error.message);
  } finally {
    $('#loading-indicator').hidden = true;
    $('#dashboard').removeAttribute('aria-busy');
    render();
  }
}

function showToast(message) {
  const toast = $('#toast');
  toast.textContent = message;
  toast.classList.add('visible');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove('visible'), 3200);
}

function askConfirmation({ title, message, action = 'Confirm', danger = true }) {
  const dialog = $('#confirm-dialog');
  $('#confirm-title').textContent = title;
  $('#confirm-message').textContent = message;
  const submit = $('#confirm-submit');
  submit.textContent = action;
  submit.className = `button${danger ? ' danger' : ''}`;
  dialog.returnValue = 'cancel';
  dialog.showModal();
  return new Promise((resolve) => {
    dialog.addEventListener(
      'close',
      () => resolve(dialog.returnValue === 'confirm'),
      { once: true },
    );
  });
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
  const { delivery, text, at } = application.lastMessage;
  $('.hint', dialog).textContent =
    `To ${application.phoneNumber} · ${DELIVERY[delivery] || 'Delivery status unavailable'}${at ? ` · ${formatTimestamp(at)}` : ''}`;
  $('pre', dialog).textContent = text;
  $('.send-links', dialog).replaceChildren(...sendLinks(application));
  dialog.showModal();
}

const formatDate = (date) => date ? date.split('-').reverse().join('/') : '—';

function formatTimestamp(value) {
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? 'Date unavailable'
    : new Intl.DateTimeFormat(undefined, {
        dateStyle: 'medium',
        timeStyle: 'short',
      }).format(date);
}

/** Resolves with the form data, or null when cancelled. */
function ask(dialog, who, defaults = {}) {
  const form = $('form', dialog);
  form.reset();
  for (const [name, value] of Object.entries(defaults)) {
    if (value && form.elements[name]) form.elements[name].value = value;
  }
  const whoElement = $('.who', dialog);
  if (whoElement) whoElement.textContent = who || '';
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

const who = (application, booking = application) =>
  `${application.name} · ${application.phoneNumber} · ${formatDate(booking.verificationDate)}`;

// The page notice sits behind modal dialogs, and their data goes stale after an action.
function closeDetails() {
  $$('.detail-dialog[open]').forEach((dialog) => dialog.close());
}

/** Runs an admin action, reloads the collections, and displays its prepared message. */
async function act(button, path, body = {}) {
  button.disabled = true;
  try {
    const result = await api(path, body);
    closeDetails();
    await load();
    showToast('Changes saved successfully.');
    if (result.application) showMessage(result.application);
  } catch (error) {
    if (!token) return;
    closeDetails();
    await load();
    setNotice(error.message);
  } finally {
    if (button.isConnected) button.disabled = false;
  }
}

function actionButton(label, onClick, className = '') {
  const button = el('button', {
    type: 'button',
    textContent: label,
    className: ['button', className].filter(Boolean).join(' '),
  });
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
        { className: 'work-checkbox' },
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

/** Books a fresh automatic slot on a date the admin picks. */
async function reschedule(button, application, path, booking) {
  // The booked venue decides the district; older applications have none.
  const place = venues.find((venue) => venue._id === booking.venueId) || application;
  const query = new URLSearchParams({
    state: place.state,
    district: place.district,
    works: booking.workTypes.length,
  });
  let slots;
  try {
    const response = await fetch(`/api/worker/slots?${query}`);
    slots = await response.json();
  } catch {
    slots = { message: 'Could not load open dates. Please retry.' };
  }
  const open = (slots.dates || []).filter((date) => date.available);
  if (!open.length) {
    closeDetails();
    setNotice(slots.message || 'No open dates. Check the venues in this district.');
    return;
  }
  const dialog = $('#date-dialog');
  $('select', dialog).replaceChildren(
    ...open.map((date) =>
      el('option', { value: date.date, textContent: formatDate(date.date) }),
    ),
  );
  const data = await ask(dialog, who(application, booking));
  if (data) await act(button, path, { date: data.get('date') });
}

const ACCOUNT_LABELS = { held: 'ON HOLD', suspended: 'SUSPENDED' };

function badge(status, text = status) {
  return el('span', {
    className: `badge ${String(status).toLowerCase()}`,
    textContent: text,
  });
}

function detailItem(label, value) {
  const valueText =
    value === undefined || value === null || value === '' ? 'Not provided' : String(value);
  return el(
    'div',
    { className: 'detail-item' },
    el('span', { className: 'detail-label', textContent: label }),
    el('span', { className: 'detail-value', textContent: valueText }),
  );
}

function detailSection(title, items, className = '') {
  return el(
    'section',
    { className: `detail-section ${className}`.trim() },
    el('h3', { textContent: title }),
    el('div', { className: 'detail-items' }, ...items),
  );
}

function scheduleRows(booking) {
  const sessions = booking.sessions || [];
  if (sessions.length) {
    return sessions.map((session) =>
      el(
        'div',
        { className: 'schedule-row' },
        el('span', { className: 'schedule-work', textContent: session.workType }),
        el('span', {
          className: 'schedule-time',
          textContent: `${session.start} – ${session.end}`,
        }),
      ),
    );
  }
  return [
    el(
      'div',
      { className: 'schedule-row' },
      el('span', { className: 'schedule-work', textContent: 'Appointment time' }),
      el('span', {
        className: 'schedule-time',
        textContent: booking.time || `Slot ${booking.slotNumber || 'to be assigned'}`,
      }),
    ),
  ];
}

function extraWork(application) {
  const request = application.workRequest;
  if (!request) return null;
  const path = `/applications/${application._id}/work-request`;
  return el(
    'section',
    { className: 'detail-section extra-work-section' },
    el(
      'div',
      { className: 'subsection-heading' },
      el('h3', { textContent: 'Additional work request' }),
      badge(request.status),
    ),
    el(
      'div',
      { className: 'detail-items' },
      detailItem('Work categories', request.workTypes.join(', ')),
      detailItem('Verification date', formatDate(request.verificationDate)),
      detailItem('Venue', request.venue),
      detailItem('Documents', request.documents),
    ),
    el('div', { className: 'schedule-list' }, ...scheduleRows(request)),
    el(
      'div',
      { className: 'actions detail-actions' },
      request.status === 'INITIATED' &&
        actionButton('Send confirmation', (button) =>
          act(button, `${path}/initiate`),
        ),
      request.status === 'PENDING' &&
        actionButton('Approve extra work', (button) =>
          approve(button, application, `${path}/approve`, request),
        ),
      actionButton(
        'New date',
        (button) => reschedule(button, application, `${path}/reschedule`, request),
        'secondary',
      ),
      actionButton(
        'Reject extra work',
        async (button) => {
          if (
            await askConfirmation({
              title: 'Reject extra work?',
              message: `Reject the extra work request from ${application.name}?`,
              action: 'Continue to rejection',
            })
          ) {
            await reject(button, application, `${path}/reject`, request);
          }
        },
        'danger',
      ),
    ),
  );
}

function accountButtons(path, account) {
  const status = account.accountStatus || 'active';
  const name = account.name || account.phoneNumber;
  const set = (label, action, title, message) =>
    actionButton(
      label,
      async (button) => {
        if (await askConfirmation({ title, message, action: label })) {
          await act(button, `${path}/account`, { action });
        }
      },
      'secondary',
    );
  return [
    status !== 'held' &&
      set(
        'Hold account',
        'hold',
        'Place account on hold?',
        `${name} can view the account but will not be able to make changes.`,
      ),
    status !== 'suspended' &&
      set(
        'Suspend account',
        'suspend',
        'Suspend this account?',
        `${name} will not be able to use the account until it is restored.`,
      ),
    status !== 'active' &&
      set(
        'Restore account',
        'restore',
        'Restore this account?',
        `${name} will regain access based on the current state settings.`,
      ),
    actionButton(
      'Delete account',
      async (button) => {
        if (
          await askConfirmation({
            title: 'Permanently delete account?',
            message: `Delete ${name}? This action cannot be undone.`,
            action: 'Delete account',
          })
        ) {
          await act(button, `${path}/delete`);
        }
      },
      'danger',
    ),
  ].filter(Boolean);
}

function applicationActions(application) {
  const open = ['INITIATED', 'PENDING'].includes(application.status);
  const path = `/applications/${application._id}`;
  return el(
    'div',
    { className: 'actions detail-actions' },
    application.status === 'INITIATED' &&
      actionButton('Send confirmation', (button) => initiate(button, application)),
    application.status === 'PENDING' &&
      actionButton('Approve application', (button) =>
        approve(button, application, `${path}/approve`, application),
      ),
    application.status === 'PENDING' &&
      actionButton(
        'Send updated confirmation',
        (button) => initiate(button, application),
        'secondary',
      ),
    open &&
      actionButton(
        'Reschedule',
        (button) => reschedule(button, application, `${path}/reschedule`, application),
        'secondary',
      ),
    open &&
      actionButton(
        'Reject application',
        async (button) => {
          if (
            await askConfirmation({
              title: 'Reject this application?',
              message: `You can provide the worker with a rejection reason in the next step.`,
              action: 'Continue to rejection',
            })
          ) {
            await reject(button, application, `${path}/reject`, application);
          }
        },
        'danger',
      ),
    application.lastMessage &&
      actionButton('View latest message', () => showMessage(application), 'secondary'),
    application.lastMessage &&
      smsConfigured &&
      actionButton('Resend SMS', (button) => act(button, `${path}/resend`), 'secondary'),
    el('div', { className: 'action-divider' }),
    ...accountButtons(path, application),
  );
}

function openApplication(application) {
  $('#application-detail-title').textContent = application.name || 'Worker details';
  $('#application-detail-content').replaceChildren(applicationDetails(application));
  $('#application-detail-dialog').showModal();
}

function applicationDetails(application) {
  const address = [application.address, application.city].filter(Boolean).join(', ');
  const accountStatus = application.accountStatus || 'active';
  return el(
    'div',
    { className: 'profile-content' },
    el(
      'div',
      { className: 'profile-identity' },
      el('span', { className: 'profile-avatar', textContent: (application.name || 'W')[0].toUpperCase() }),
      el(
        'div',
        {},
        el('strong', { textContent: application.name || 'Worker' }),
        el('span', {
          className: 'muted',
          textContent: application.applicationNumber || 'Application number unavailable',
        }),
      ),
      badge(application.status),
      ACCOUNT_LABELS[accountStatus] && badge(accountStatus, ACCOUNT_LABELS[accountStatus]),
    ),
    detailSection('Personal information', [
      detailItem('Full name', application.name),
      detailItem('Age', application.age),
      detailItem('Email', application.email),
      detailItem('Language', application.language),
    ]),
    detailSection('Contact and location', [
      detailItem('Mobile number', application.phoneNumber),
      detailItem('State', application.state),
      detailItem('District', application.district),
      detailItem('Address', address),
      detailItem('PIN code', application.pinCode),
    ]),
    detailSection('Work and verification', [
      detailItem('Work categories', (application.workTypes || []).join(', ')),
      detailItem(
        application.status === 'APPROVED' ? 'Verified work' : 'Applied work',
        (application.workTypes || []).join(', '),
      ),
      detailItem('Not passed', (application.failedWorks || []).join(', ')),
      detailItem('Verification date', formatDate(application.verificationDate)),
      detailItem('Venue', application.venue),
      detailItem('Documents to bring', application.documents),
      application.rejectionReason &&
        detailItem('Rejection reason', application.rejectionReason),
    ]),
    el('div', { className: 'schedule-list' }, ...scheduleRows(application)),
    application.lastMessage &&
      detailSection('Latest message', [
        detailItem('Delivery', DELIVERY[application.lastMessage.delivery]),
        detailItem(
          'Sent',
          application.lastMessage.at
            ? formatTimestamp(application.lastMessage.at)
            : 'Date unavailable',
        ),
      ]),
    applicationActions(application),
    extraWork(application),
  );
}

function statusTabs() {
  const values = ['ALL', ...STATUSES, EXTRA];
  $('#tabs').replaceChildren(
    ...values.map((value) => {
      const count = applications.filter((application) => inFilter(application, value)).length;
      const button = actionButton(
        `${value === 'ALL' ? 'All applications' : value === EXTRA ? 'Extra work' : value} ${count}`,
        () => {
          filter = value;
          renderApplications();
        },
        value === filter ? 'selected' : 'secondary',
      );
      button.setAttribute('aria-pressed', String(value === filter));
      return button;
    }),
  );
}

const inFilter = (application, value) =>
  value === 'ALL' ||
  (value === EXTRA
    ? Boolean(application.workRequest)
    : application.status === value);

function emptyState(title, message) {
  return el(
    'div',
    { className: 'empty-state' },
    el('span', { className: 'empty-icon', textContent: '—' }),
    el('strong', { textContent: title }),
    el('p', { className: 'muted', textContent: message }),
  );
}

function renderApplications() {
  statusTabs();
  const query = $('#search').value.trim().toLowerCase();
  const date = $('#date').value;
  const shown = applications.filter((application) => {
    const matchesDate =
      !date ||
      application.verificationDate === date ||
      application.workRequest?.verificationDate === date;
    const searchable = [
      application.name,
      application.email,
      application.phoneNumber,
      application.applicationNumber,
      application.district,
      application.state,
      ...(application.workTypes || []),
    ]
      .join(' ')
      .toLowerCase();
    return inFilter(application, filter) && matchesDate && searchable.includes(query);
  });

  const tableBody = $('#application-table-body');
  if (!shown.length) {
    tableBody.replaceChildren(
      el(
        'tr',
        {},
        el(
          'td',
          { colSpan: 7 },
          emptyState('No applications found', 'Try changing your search or filters.'),
        ),
      ),
    );
    $('#list').replaceChildren(
      emptyState('No applications found', 'Try changing your search or filters.'),
    );
    return;
  }
  tableBody.replaceChildren(...shown.map(applicationRow));
  $('#list').replaceChildren(...shown.map(applicationCard));
}

function applicationRow(application) {
  const worker = el(
    'div',
    { className: 'table-person' },
    el('span', { className: 'record-avatar', textContent: (application.name || 'W')[0].toUpperCase() }),
    el(
      'span',
      {},
      el('strong', { textContent: application.name || 'Worker' }),
      el('small', { textContent: application.applicationNumber }),
    ),
  );
  const workText = (application.workTypes || []).join(', ');
  const date = application.workRequest?.verificationDate || application.verificationDate;
  return el(
    'tr',
    {},
    el('td', {}, worker),
    el('td', { textContent: application.phoneNumber || '—' }),
    el('td', { textContent: [application.district, application.state].filter(Boolean).join(', ') || '—' }),
    el('td', {}, el('span', { className: 'work-cell', textContent: workText || '—' })),
    el('td', {}, badge(application.status)),
    el('td', { textContent: formatDate(date) }),
    el(
      'td',
      {},
      actionButton('View', () => openApplication(application), 'secondary small-button'),
    ),
  );
}

function applicationCard(application) {
  return el(
    'article',
    { className: 'mobile-record-card' },
    el(
      'div',
      { className: 'mobile-record-heading' },
      el(
        'div',
        { className: 'table-person' },
        el('span', { className: 'record-avatar', textContent: (application.name || 'W')[0].toUpperCase() }),
        el(
          'span',
          {},
          el('strong', { textContent: application.name || 'Worker' }),
          el('small', { textContent: application.applicationNumber }),
        ),
      ),
      badge(application.status),
    ),
    el(
      'div',
      { className: 'mobile-record-meta' },
      detailItem('Mobile', application.phoneNumber),
      detailItem('District', [application.district, application.state].filter(Boolean).join(', ')),
      detailItem('Work', (application.workTypes || []).join(', ')),
      detailItem(
        'Verification',
        formatDate(application.workRequest?.verificationDate || application.verificationDate),
      ),
    ),
    actionButton('View application', () => openApplication(application), 'secondary'),
  );
}

const option = (value) => el('option', { value, textContent: value });

function showDistricts(form) {
  const state = states.find((item) => item.name === form.elements.state.value);
  form.elements.district.replaceChildren(
    ...(state?.districts || []).map((district) => option(district.name)),
  );
}

async function editVenue(button, venue) {
  const dialog = $('#venue-dialog');
  const form = $('form', dialog);
  const { state, district } = form.elements;
  $('h2', dialog).textContent = venue ? 'Edit venue' : 'Add a venue';
  state.replaceChildren(
    ...(venue ? [option(venue.state)] : enabledFirst(states).map((item) => option(item.name))),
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
    { className: 'record-card venue-card' },
    el(
      'div',
      { className: 'record-card-heading' },
      el('span', { className: 'record-card-icon' }, icon('venues')),
      el('div', {}, el('h3', { textContent: venue.name }), badge('ACTIVE', 'Available')),
    ),
    el(
      'div',
      { className: 'record-card-details' },
      el('p', {}, icon('pin'), el('span', { textContent: `${venue.district}, ${venue.state}` })),
      detailItem('Address', venue.address),
      detailItem('PIN code', venue.pinCode),
      detailItem('Documents', venue.documents),
    ),
    el(
      'div',
      { className: 'actions record-actions' },
      actionButton('Edit venue', (button) => editVenue(button, venue), 'secondary'),
      actionButton(
        'Delete',
        async (button) => {
          if (
            await askConfirmation({
              title: 'Delete this venue?',
              message: `Delete ${venue.name}? If workers are booked here, the venue cannot be removed.`,
              action: 'Delete venue',
            })
          ) {
            await act(button, `/venues/${venue._id}/delete`);
          }
        },
        'danger',
      ),
    ),
  );
}

function renderVenues() {
  const districts = [...new Set(venues.map((venue) => venue.district))].sort();
  const filterSelect = $('#venue-district-filter');
  const currentDistrict = filterSelect.value;
  const allDistricts = option('');
  allDistricts.textContent = 'All districts';
  filterSelect.replaceChildren(allDistricts, ...districts.map(option));
  if (districts.includes(currentDistrict)) filterSelect.value = currentDistrict;

  const query = $('#venue-search').value.trim().toLowerCase();
  const district = filterSelect.value;
  const shown = venues.filter((venue) => {
    const searchable = [
      venue.name,
      venue.address,
      venue.pinCode,
      venue.district,
      venue.state,
      venue.documents,
    ]
      .join(' ')
      .toLowerCase();
    return (!district || venue.district === district) && searchable.includes(query);
  });
  fill(
    '#venue-list',
    shown.map(venueCard),
    'No venues match these filters.',
    'Venues will appear here when they are added.',
  );
}

function customerActions(customer) {
  return el(
    'div',
    { className: 'actions detail-actions' },
    ...accountButtons(`/customers/${customer._id}`, customer),
  );
}

function customerDetails(customer) {
  const status = customer.accountStatus || 'active';
  return el(
    'div',
    { className: 'profile-content' },
    el(
      'div',
      { className: 'profile-identity' },
      el('span', { className: 'profile-avatar', textContent: (customer.name || 'C')[0].toUpperCase() }),
      el(
        'div',
        {},
        el('strong', { textContent: customer.name || 'Profile not set up' }),
        el('span', { className: 'muted', textContent: customer.accountNumber || 'Account number unavailable' }),
      ),
      badge(status, ACCOUNT_LABELS[status] || 'ACTIVE'),
    ),
    detailSection('Contact and account', [
      detailItem('Mobile number', customer.phoneNumber),
      detailItem('Account number', customer.accountNumber),
      detailItem('Account status', ACCOUNT_LABELS[status] || 'Active'),
    ]),
    detailSection('Location', [
      detailItem('State', customer.state),
      detailItem('District', customer.district),
    ]),
    customerActions(customer),
  );
}

function openCustomer(customer) {
  $('#customer-detail-title').textContent = customer.name || 'Customer profile';
  $('#customer-detail-content').replaceChildren(customerDetails(customer));
  $('#customer-detail-dialog').showModal();
}

function customerRow(customer) {
  const status = customer.accountStatus || 'active';
  const person = el(
    'div',
    { className: 'table-person' },
    el('span', { className: 'record-avatar customer-avatar', textContent: (customer.name || 'C')[0].toUpperCase() }),
    el(
      'span',
      {},
      el('strong', { textContent: customer.name || 'Profile not set up' }),
      el('small', { textContent: customer.accountNumber || 'Account number unavailable' }),
    ),
  );
  return el(
    'tr',
    {},
    el('td', {}, person),
    el('td', { textContent: customer.accountNumber || '—' }),
    el('td', { textContent: customer.phoneNumber || '—' }),
    el('td', { textContent: [customer.district, customer.state].filter(Boolean).join(', ') || '—' }),
    el('td', {}, badge(status, ACCOUNT_LABELS[status] || 'ACTIVE')),
    el('td', {}, actionButton('View profile', () => openCustomer(customer), 'secondary small-button')),
  );
}

function customerCard(customer) {
  const status = customer.accountStatus || 'active';
  return el(
    'article',
    { className: 'mobile-record-card' },
    el(
      'div',
      { className: 'mobile-record-heading' },
      el(
        'div',
        { className: 'table-person' },
        el('span', { className: 'record-avatar customer-avatar', textContent: (customer.name || 'C')[0].toUpperCase() }),
        el(
          'span',
          {},
          el('strong', { textContent: customer.name || 'Profile not set up' }),
          el('small', { textContent: customer.accountNumber || 'Account number unavailable' }),
        ),
      ),
      badge(status, ACCOUNT_LABELS[status] || 'ACTIVE'),
    ),
    el(
      'div',
      { className: 'mobile-record-meta' },
      detailItem('Mobile', customer.phoneNumber),
      detailItem('District', [customer.district, customer.state].filter(Boolean).join(', ')),
    ),
    actionButton('View customer', () => openCustomer(customer), 'secondary'),
  );
}

function renderCustomers() {
  const query = $('#customer-search').value.trim().toLowerCase();
  const shown = customers.filter((customer) =>
    [customer.name, customer.phoneNumber, customer.accountNumber, customer.district, customer.state]
      .join(' ')
      .toLowerCase()
      .includes(query),
  );
  if (!shown.length) {
    const empty = emptyState('No customers found', 'Try changing your search.');
    $('#customer-table-body').replaceChildren(
      el('tr', {}, el('td', { colSpan: 6 }, empty)),
    );
    $('#customer-list').replaceChildren(
      emptyState('No customers found', 'Try changing your search.'),
    );
    return;
  }
  $('#customer-table-body').replaceChildren(...shown.map(customerRow));
  $('#customer-list').replaceChildren(...shown.map(customerCard));
}

function renderOverview() {
  const count = (status) =>
    applications.filter((application) => application.status === status).length;
  const registeredWorkers = applications.filter(
    (application) => Boolean(application.firebaseUid),
  ).length;
  const stats = [
    ['workers', 'Registered workers', registeredWorkers, 'Verified sign-in linked'],
    ['customers', 'Customers', customers.length, 'Registered customer accounts'],
    ['applications', 'Applications', applications.length, 'All worker submissions'],
    ['approved', 'Approved workers', count('APPROVED'), 'Verification completed'],
    ['pending', 'Pending applications', count('PENDING'), 'Awaiting verification'],
    ['rejected', 'Rejected applications', count('REJECTED'), 'Closed submissions'],
    ['venues', 'Venue locations', venues.length, 'Configured verification venues'],
    ['states', 'Enabled states', stateAccess.filter((state) => state.enabled).length, `of ${stateAccess.length} states`],
  ];
  $('#stats-grid').replaceChildren(
    ...stats.map(([glyph, label, value, note]) =>
      el(
        'article',
        { className: 'stat-card' },
        el('div', { className: `stat-icon ${glyph}` }, icon(glyph)),
        el('span', { className: 'stat-label', textContent: label }),
        el('strong', { className: 'stat-value', textContent: Number(value).toLocaleString() }),
        el('span', { className: 'stat-note', textContent: note }),
      ),
    ),
  );

  const recent = [...applications]
    .sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0))
    .slice(0, 5);
  if (recent.length) {
    $('#recent-applications').replaceChildren(
      el(
        'div',
        { className: 'recent-list' },
        ...recent.map((application) =>
          el(
            'button',
            {
              type: 'button',
              className: 'recent-row',
              onclick: () => openApplication(application),
            },
            el(
              'span',
              { className: 'table-person' },
              el('span', { className: 'record-avatar', textContent: (application.name || 'W')[0].toUpperCase() }),
              el(
                'span',
                {},
                el('strong', { textContent: application.name || 'Worker' }),
                el('small', { textContent: application.applicationNumber }),
              ),
            ),
            badge(application.status),
            el('span', { className: 'recent-date', textContent: formatDate(application.verificationDate) }),
          ),
        ),
      ),
    );
  } else {
    $('#recent-applications').replaceChildren(
      emptyState('No applications yet', 'New worker submissions will appear here.'),
    );
  }

  const statusCounts = STATUSES.map((status) => [status, count(status)]);
  const maxCount = Math.max(1, applications.length);
  $('#operations-snapshot').replaceChildren(
    ...statusCounts.map(([status, value]) =>
      el(
        'div',
        { className: 'snapshot-row' },
        el(
          'div',
          { className: 'snapshot-label' },
          badge(status),
          el('strong', { textContent: value.toLocaleString() }),
        ),
        el(
          'div',
          { className: 'meter' },
          el('span', {
            className: `meter-fill ${String(status).toLowerCase()}`,
            style: `width: ${Math.round((value / maxCount) * 100)}%`,
          }),
        ),
      ),
    ),
  );
}

function fill(selector, items, emptyTitle, emptyMessage) {
  $(selector).replaceChildren(
    ...(items.length
      ? items
      : [emptyState(emptyTitle, emptyMessage || 'There is nothing to show yet.')]),
  );
}

const enabledFirst = (list) => {
  const enabled = new Set(
    stateAccess.filter((state) => state.enabled).map((state) => state.name),
  );
  return [...list].sort((a, b) => Number(enabled.has(b.name)) - Number(enabled.has(a.name)));
};

function stateCard({ name, enabled }) {
  const workers = applications.filter((application) => application.state === name).length;
  const customerCount = customers.filter((customer) => customer.state === name).length;
  const venueCount = venues.filter((venue) => venue.state === name).length;
  const message = enabled
    ? `Disable ${name}? Workers and customers there will be blocked until the state is enabled again.`
    : `Enable ${name}? Workers and customers there can register and sign in.`;
  return el(
    'article',
    { className: 'record-card state-card' },
    el(
      'div',
      { className: 'record-card-heading' },
      el('span', { className: 'record-card-icon' }, icon('states')),
      el(
        'div',
        {},
        el('h3', { textContent: name }),
        badge(enabled ? 'enabled' : 'disabled', enabled ? 'Enabled' : 'Disabled'),
      ),
    ),
    el(
      'div',
      { className: 'state-metrics' },
      el('div', {}, el('strong', { textContent: workers.toLocaleString() }), el('span', { textContent: 'Workers' })),
      el('div', {}, el('strong', { textContent: customerCount.toLocaleString() }), el('span', { textContent: 'Customers' })),
      el('div', {}, el('strong', { textContent: venueCount.toLocaleString() }), el('span', { textContent: 'Venues' })),
    ),
    actionButton(
      enabled ? 'Disable state' : 'Enable state',
      async (button) => {
        if (
          await askConfirmation({
            title: `${enabled ? 'Disable' : 'Enable'} ${name}?`,
            message,
            action: enabled ? 'Disable state' : 'Enable state',
          })
        ) {
          await act(button, '/states', { name, enabled: !enabled });
        }
      },
      enabled ? 'secondary state-action' : 'state-action',
    ),
  );
}

function renderStates() {
  const query = $('#state-search').value.trim().toLowerCase();
  const shown = enabledFirst(stateAccess).filter((state) =>
    state.name.toLowerCase().includes(query),
  );
  fill(
    '#state-list',
    shown.map(stateCard),
    'No states found',
    'Try changing your search.',
  );
}

function render() {
  for (const name of SECTIONS) {
    const view = $(`#${name.toLowerCase()}-view`);
    if (view) view.hidden = name !== section;
    const item = $(`[data-section="${name}"]`);
    if (item) {
      item.classList.toggle('active', name === section);
      if (name === section) item.setAttribute('aria-current', 'page');
      else item.removeAttribute('aria-current');
    }
  }
  $('#page-title').textContent = section;
  $('#breadcrumb-current').textContent = section;
  const description = $('#page-description');
  if (description) description.textContent = SECTION_COPY[section];
  $('#pending-nav-count').textContent = String(
    applications.filter((application) => application.status === 'PENDING').length,
  );
  $('#pending-nav-count').hidden = !Number($('#pending-nav-count').textContent);
  renderOverview();
  renderApplications();
  renderVenues();
  renderCustomers();
  renderStates();
  closeSidebar();
}

function closeSidebar() {
  const dashboard = $('#dashboard');
  const button = $('#sidebar-toggle');
  const isMobile = window.matchMedia('(max-width: 860px)').matches;
  dashboard.classList.remove('sidebar-open');
  const expanded = isMobile
    ? false
    : !dashboard.classList.contains('sidebar-collapsed');
  button.setAttribute('aria-expanded', String(expanded));
  button.setAttribute(
    'aria-label',
    isMobile
      ? 'Open navigation'
      : expanded
        ? 'Collapse navigation'
        : 'Expand navigation',
  );
}

function toggleSidebar() {
  const dashboard = $('#dashboard');
  const button = $('#sidebar-toggle');
  const isMobile = window.matchMedia('(max-width: 860px)').matches;
  if (isMobile) {
    const open = dashboard.classList.toggle('sidebar-open');
    button.setAttribute('aria-expanded', String(open));
    button.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
  } else {
    const collapsed = dashboard.classList.toggle('sidebar-collapsed');
    button.setAttribute('aria-expanded', String(!collapsed));
    button.setAttribute(
      'aria-label',
      collapsed ? 'Expand navigation' : 'Collapse navigation',
    );
  }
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
$('#sidebar-toggle').addEventListener('click', toggleSidebar);
$('#sidebar-scrim').addEventListener('click', closeSidebar);
$('#sections').addEventListener('click', (event) => {
  const button = event.target.closest('[data-section]');
  if (!button) return;
  section = button.dataset.section;
  render();
});
$$('[data-go]').forEach((button) => {
  button.addEventListener('click', () => {
    section = button.dataset.go;
    render();
  });
});
$('#search').addEventListener('input', renderApplications);
$('#date').addEventListener('input', renderApplications);
$('#venue-search').addEventListener('input', renderVenues);
$('#venue-district-filter').addEventListener('change', renderVenues);
$('#customer-search').addEventListener('input', renderCustomers);
$('#state-search').addEventListener('input', renderStates);
$('#add-venue').addEventListener('click', (event) => editVenue(event.currentTarget));
$('#venue-dialog select[name="state"]').addEventListener('change', (event) =>
  showDistricts(event.target.form),
);
$$('.dialog-close').forEach((button) => {
  button.addEventListener('click', () => button.closest('dialog').close('cancel'));
});

if (token) load();
else showLogin();
