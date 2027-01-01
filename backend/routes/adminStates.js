const express = require('express');

const { ApiError } = require('../errors');
const { enabledStates, setStateEnabled } = require('../services/stateService');
const { states } = require('../public/admin/districts.json');

// Mounted behind the admin sign-in.
const router = express.Router();

async function stateList() {
  const enabled = new Set(await enabledStates());
  return states.map(({ name }) => ({ name, enabled: enabled.has(name) }));
}

router.get('/', async (req, res) => {
  res.json({ states: await stateList() });
});

router.post('/', async (req, res) => {
  const { name, enabled } = req.body || {};
  if (!states.some((s) => s.name === name) || typeof enabled !== 'boolean') {
    throw new ApiError(400, 'invalid_details', 'Choose a state from the list.');
  }
  await setStateEnabled(name, enabled);
  res.json({ states: await stateList() });
});

module.exports = router;
