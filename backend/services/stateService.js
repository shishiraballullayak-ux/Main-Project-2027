const StateSettings = require('../models/StateSettings');
const { ApiError } = require('../errors');

const SETTINGS_ID = 'states';
// Used until an admin changes the list.
const DEFAULT_STATES = ['Kerala'];

async function enabledStates() {
  const settings = await StateSettings.findById(SETTINGS_ID).lean();
  return settings?.enabled ?? DEFAULT_STATES;
}

async function setStateEnabled(name, enabled) {
  const states = new Set(await enabledStates());
  if (enabled) states.add(name);
  else states.delete(name);
  await StateSettings.updateOne(
    { _id: SETTINGS_ID },
    { $set: { enabled: [...states] } },
    { upsert: true },
  );
}

/** Accounts without a state yet, such as new customers, are let through. */
async function assertStateEnabled(state) {
  if (!state || (await enabledStates()).includes(state)) return;
  throw new ApiError(
    403,
    'state_unavailable',
    `AgriHire is not available in ${state} yet.`,
  );
}

module.exports = { assertStateEnabled, enabledStates, setStateEnabled };
