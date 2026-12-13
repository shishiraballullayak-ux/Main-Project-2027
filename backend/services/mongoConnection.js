const INITIAL_RETRY_DELAY_MS = 2000;
const MAX_RETRY_DELAY_MS = 30000;

function sleep(milliseconds) {
  return new Promise((resolve) => setTimeout(resolve, milliseconds));
}

async function connectWithRetry(
  connect,
  {
    initialDelayMs = INITIAL_RETRY_DELAY_MS,
    maxDelayMs = MAX_RETRY_DELAY_MS,
    wait = sleep,
    log = console.error,
  } = {},
) {
  let delayMs = initialDelayMs;

  while (true) {
    try {
      return await connect();
    } catch (error) {
      const errorType = error.code || error.name || 'unknown error';
      log(`MongoDB connection failed (${errorType}); retrying in ${delayMs}ms.`);
      await wait(delayMs);
      delayMs = Math.min(delayMs * 2, maxDelayMs);
    }
  }
}

module.exports = { connectWithRetry };
