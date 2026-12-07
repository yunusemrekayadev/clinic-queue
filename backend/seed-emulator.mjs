import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const projectId = 'demo-clinic-queue';
process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';
const documents = 'projects/' + projectId + '/databases/(default)/documents';
const firestore = 'http://127.0.0.1:8080/v1/' + documents;
const headers = { Authorization: 'Bearer owner', 'Content-Type': 'application/json' };

const app = initializeApp({
  projectId,
  credential: {
    async getAccessToken() {
      return { access_token: 'owner', expires_in: 3600 };
    },
  },
});
const auth = getAuth(app);

const people = [
  { uid: 'clinic-patient', email: 'patient@example.test', password: 'demo-patient-only' },
  { uid: 'clinic-staff', email: 'staff@example.test', password: 'demo-staff-only' },
];
for (const person of people) {
  try {
    await auth.getUser(person.uid);
    await auth.updateUser(person.uid, { email: person.email, password: person.password });
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    await auth.createUser(person);
  }
}
await auth.setCustomUserClaims('clinic-staff', { queue_staff: true });
const entries = [
  ['clinic-patient', 12, 'waiting'],
  ['fixture-13', 13, 'waiting'],
  ['fixture-14', 14, 'deferred'],
];
for (const [id, number, status] of entries) {
  const read = await fetch(firestore + '/tickets/' + id, { headers });
  if (read.ok) continue;
  if (read.status !== 404) throw new Error('Could not read emulator ticket: ' + read.status);
  const created = await fetch(firestore + ':commit', {
    method: 'POST',
    headers,
    body: JSON.stringify({ writes: [{
      update: {
        name: documents + '/tickets/' + id,
        fields: {
          number: { integerValue: String(number) },
          status: { stringValue: status },
          revision: { integerValue: '0' },
        },
      },
      updateTransforms: [{ fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' }],
      currentDocument: { exists: false },
    }] }),
  });
  if (!created.ok && created.status !== 409) {
    throw new Error('Could not seed emulator ticket: ' + created.status);
  }
}
console.log('Seeded fictional accounts and any missing tickets in the local emulators.');
