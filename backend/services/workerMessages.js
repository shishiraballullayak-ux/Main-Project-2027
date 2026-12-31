const formatDate = (date) => date.split('-').reverse().join('-');

const slot = (a) =>
  `AgriHire: Hi ${a.name}, your verification slot is confirmed.\n` +
  `Application: ${a.applicationNumber}\n` +
  `Date: ${formatDate(a.verificationDate)} (Slot ${a.slotNumber})\n` +
  `Time: ${a.time}\n` +
  `Venue: ${a.venue}\n` +
  `Bring: ${a.documents}`;

const approved = (a) =>
  `AgriHire: Congratulations ${a.name}! Your worker application ${a.applicationNumber} ` +
  `is APPROVED. In the AgriHire app choose "I'm a Worker" > Login and use ` +
  `${a.phoneNumber} to receive your OTP.`;

const rejected = (a) =>
  `AgriHire: Hi ${a.name}, your worker application ${a.applicationNumber} was ` +
  `not approved. Reason: ${a.rejectionReason}. You can apply again in the app.`;

module.exports = { approved, rejected, slot };
