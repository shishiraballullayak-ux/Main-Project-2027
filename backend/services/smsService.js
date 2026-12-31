const DEFAULT_URL = 'https://api.sms-gate.app/3rdparty/v1/messages';

/**
 * Sends through SMSGate, a free app that uses an Android phone's own SIM.
 * Returns "manual" when it is not configured, so the admin sends it by hand.
 */
async function sendSms(
  phoneNumber,
  message,
  { env = process.env, fetchImpl = fetch } = {},
) {
  const { SMSGATE_USERNAME: username, SMSGATE_PASSWORD: password } = env;
  if (!username || !password) return 'manual';

  try {
    const response = await fetchImpl(env.SMSGATE_URL || DEFAULT_URL, {
      method: 'POST',
      headers: {
        authorization: `Basic ${Buffer.from(`${username}:${password}`).toString('base64')}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({
        textMessage: { text: message },
        phoneNumbers: [phoneNumber],
      }),
      signal: AbortSignal.timeout(10000),
    });
    if (response.ok) return 'queued';
    console.error('SMS gateway rejected the message:', response.status);
  } catch (error) {
    console.error('SMS gateway unreachable:', error.name);
  }
  return 'failed';
}

module.exports = { sendSms };
