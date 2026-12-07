import { before, beforeEach, after, test } from 'node:test';
import { readFile } from 'node:fs/promises';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, limit, orderBy, query,
  serverTimestamp, setDoc, updateDoc, where,
} from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-clinic-queue',
    firestore: { rules: await readFile('firestore.rules', 'utf8') },
  });
});
after(async () => { if (env) await env.cleanup(); });
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'tickets/alice'), {
      number: 12, status: 'waiting', revision: 0, updatedAt: serverTimestamp(),
    });
    await setDoc(doc(db, 'tickets/bob'), {
      number: 13, status: 'called', revision: 2, updatedAt: serverTimestamp(),
    });
  });
});

const patient = () => env.authenticatedContext('alice').firestore();
const staff = () => env.authenticatedContext('worker', { queue_staff: true }).firestore();
const change = (status, revision) => ({ status, revision, updatedAt: serverTimestamp() });

test('patients can read their ticket and cannot access another ticket or enumerate the queue', async () => {
  const db = patient();
  await assertSucceeds(getDoc(doc(db, 'tickets/alice')));
  await assertFails(getDoc(doc(db, 'tickets/bob')));
  await assertFails(getDocs(query(collection(db, 'tickets'), limit(10))));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'tickets/alice')));
  await assertFails(updateDoc(doc(db, 'tickets/alice'), change('called', 1)));
});

test('staff can use the bounded active queue query and its full transition path', async () => {
  const db = staff();
  await assertSucceeds(getDocs(query(collection(db, 'tickets'),
    where('status', 'in', ['waiting', 'called', 'deferred']), orderBy('number'), limit(100))));
  await assertFails(getDocs(collection(db, 'tickets')));
  await assertFails(getDocs(query(collection(db, 'tickets'), limit(101))));
  const ticket = doc(db, 'tickets/alice');
  await assertSucceeds(updateDoc(ticket, change('called', 1)));
  await assertSucceeds(updateDoc(ticket, change('deferred', 2)));
  await assertSucceeds(updateDoc(ticket, change('called', 3)));
  await assertSucceeds(updateDoc(ticket, change('completed', 4)));
  await assertFails(updateDoc(ticket, change('called', 5)));
});

test('status changes reject skips, stale revisions, timestamps and extra fields', async () => {
  const ticket = doc(staff(), 'tickets/alice');
  await assertFails(updateDoc(ticket, change('completed', 1)));
  await assertFails(updateDoc(ticket, change('called', 2)));
  await assertFails(updateDoc(ticket, { ...change('called', 1), number: 27 }));
  await assertFails(updateDoc(ticket, { ...change('called', 1), notes: 'fixture only' }));
  await assertFails(updateDoc(ticket, { ...change('called', 1), updatedAt: new Date(0) }));
});

test('the role claim must be boolean and ticket provisioning stays server-side', async () => {
  const fakeRole = env.authenticatedContext('alice', { queue_staff: 'true' }).firestore();
  await assertFails(updateDoc(doc(fakeRole, 'tickets/alice'), change('called', 1)));
  const db = staff();
  await assertFails(setDoc(doc(db, 'tickets/new'), { number: 100, ...change('waiting', 0) }));
  await assertFails(deleteDoc(doc(db, 'tickets/alice')));
});
