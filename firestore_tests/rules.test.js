// Who may read and write what. Run from this folder with: npm run emulate
import { readFileSync } from 'node:fs';
import { after, beforeEach, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'demo-goaltree',
  firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
});

const goal = { title: 'Learn to sail', progress: 0, parentId: null };
const as = (uid) => env.authenticatedContext(uid).firestore();
const signedOut = () => env.unauthenticatedContext().firestore();
const node = (db, owner, id = 'a') => doc(db, 'users', owner, 'nodes', id);

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled((context) =>
    setDoc(node(context.firestore(), 'amal'), goal),
  );
});

after(() => env.cleanup());

test('a person reads and changes their own goals', async () => {
  const db = as('amal');

  await assertSucceeds(getDoc(node(db, 'amal')));
  await assertSucceeds(getDocs(collection(db, 'users', 'amal', 'nodes')));
  await assertSucceeds(setDoc(node(db, 'amal', 'b'), goal));
  await assertSucceeds(updateDoc(node(db, 'amal'), { progress: 100 }));
  await assertSucceeds(deleteDoc(node(db, 'amal')));
});

test('nobody else can read or write them', async () => {
  for (const db of [as('sam'), signedOut()]) {
    await assertFails(getDoc(node(db, 'amal')));
    await assertFails(getDocs(collection(db, 'users', 'amal', 'nodes')));
    await assertFails(setDoc(node(db, 'amal', 'b'), goal));
    await assertFails(updateDoc(node(db, 'amal'), { title: 'Mine now' }));
    await assertFails(deleteDoc(node(db, 'amal')));
  }
});

test('a goal must have a title and a sensible progress', async () => {
  const db = as('amal');
  const bad = [
    { ...goal, title: '' },
    { ...goal, title: 7 },
    { ...goal, progress: 101 },
    { ...goal, progress: -1 },
    { ...goal, progress: 'half' },
    { ...goal, parentId: 3 },
  ];

  for (const data of bad) {
    await assertFails(setDoc(node(db, 'amal', 'b'), data));
  }
});

test('nothing outside the goals is open', async () => {
  const db = as('amal');

  await assertFails(setDoc(doc(db, 'users', 'amal'), { plus: true }));
  await assertFails(getDoc(doc(db, 'anything', 'else')));
});
