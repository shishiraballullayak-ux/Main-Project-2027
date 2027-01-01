const formatDate = (date) => date.split('-').reverse().join('-');

// Applications from before automatic allocation have only a single time.
const schedule = (a) =>
  a.sessions?.length
    ? a.sessions
        .map((s) => `${s.workType}: ${s.start} - ${s.end}\n`)
        .join('')
    : `Time: ${a.time}\n`;

const slot = (a) =>
  `AgriHire: Hi ${a.name}, your verification slot is confirmed.\n` +
  `Application: ${a.applicationNumber}\n` +
  `Date: ${formatDate(a.verificationDate)}\n` +
  schedule(a) +
  `Venue: ${a.venue}\n` +
  `Bring: ${a.documents}`;

const results = (passed, failed) =>
  `Verified work: ${passed.join(', ')}.` +
  (failed.length
    ? ` Not passed: ${failed.join(', ')}. You can apply again from My Profile.`
    : '');

const approved = (a) =>
  `AgriHire: Congratulations ${a.name}! Your worker application ${a.applicationNumber} ` +
  `is APPROVED. ${results(a.workTypes, a.failedWorks || [])} ` +
  `In the AgriHire app choose "I'm a Worker" > Login and use ` +
  `${a.phoneNumber} to receive your OTP.`;

const rejected = (a) =>
  `AgriHire: Hi ${a.name}, your worker application ${a.applicationNumber} was ` +
  `not approved. Reason: ${a.rejectionReason}. You can apply again in the app.`;

const worksApproved = (a, passed, failed) =>
  `AgriHire: Hi ${a.name}, your request for more work is complete. ` +
  results(passed, failed);

const worksRejected = (a, works, reason) =>
  `AgriHire: Hi ${a.name}, your request to add ${works.join(', ')} was not ` +
  `approved. Reason: ${reason}. You can apply again from My Profile.`;

module.exports = { approved, rejected, slot, worksApproved, worksRejected };
