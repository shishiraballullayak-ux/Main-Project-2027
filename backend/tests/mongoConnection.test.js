const assert = require('node:assert/strict');
const test = require('node:test');

const { connectWithRetry } = require('../services/mongoConnection');

test('retries failed MongoDB connections with capped backoff', async () => {
  let attempts = 0;
  const delays = [];
  const logs = [];

  const result = await connectWithRetry(
    async () => {
      attempts += 1;
      if (attempts < 4) {
        const error = new Error('connection unavailable');
        error.code = 'ECONNRESET';
        throw error;
      }
      return 'connected';
    },
    {
      initialDelayMs: 5,
      maxDelayMs: 8,
      wait: async (delayMs) => delays.push(delayMs),
      log: (message) => logs.push(message),
    },
  );

  assert.equal(result, 'connected');
  assert.equal(attempts, 4);
  assert.deepEqual(delays, [5, 8, 8]);
  assert.equal(logs.length, 3);
  assert.ok(logs.every((message) => message.includes('ECONNRESET')));
});
