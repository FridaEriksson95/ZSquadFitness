import {readFileSync} from 'node:fs';
import {after, before, beforeEach, describe, test} from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collectionGroup,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

let env;

const classDoc = {
  title: 'Zumba',
  date: 'Onsdag 7 januari',
  time: '17.00 - 18.00',
  spotsTotal: 2,
  spotsBooked: 0,
};

const booking = (classId) => ({
  classId,
  title: 'Zumba',
  sendConfirmation: false,
  confirmationStatus: 'skipped',
});

function db(uid) {
  return env.authenticatedContext(uid).firestore();
}

async function seed(data) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const fs = ctx.firestore();
    for (const [path, value] of Object.entries(data)) {
      await setDoc(doc(fs, path), value);
    }
  });
}

function book(fs, uid, classId, spotsBooked) {
  const batch = writeBatch(fs);
  batch.update(doc(fs, 'classes', classId), {spotsBooked});
  batch.set(doc(fs, 'users', uid, 'bookings', classId), booking(classId));
  return batch.commit();
}

function cancel(fs, uid, classId, spotsBooked) {
  const batch = writeBatch(fs);
  batch.update(doc(fs, 'classes', classId), {spotsBooked});
  batch.delete(doc(fs, 'users', uid, 'bookings', classId));
  return batch.commit();
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-zsquadfitness',
    firestore: {
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed({
    'users/admin': {Name: 'Admin', isAdmin: true},
    'users/anna': {Name: 'Anna', Phone: '0701234567'},
    'users/bert': {Name: 'Bert'},
    'classes/c1': classDoc,
  });
});

describe('users', () => {
  test('a new user can create their own profile', async () => {
    await assertSucceeds(setDoc(doc(db('new'), 'users/new'), {Name: 'Ny', Id: 'new'}));
  });

  test('a new user cannot make themselves admin', async () => {
    await assertFails(setDoc(doc(db('new'), 'users/new'), {Name: 'Ny', isAdmin: true}));
  });

  test('a user can edit name and phone but not isAdmin', async () => {
    const fs = db('anna');
    await assertSucceeds(updateDoc(doc(fs, 'users/anna'), {Name: 'Anna B', Phone: '0707654321'}));
    await assertFails(updateDoc(doc(fs, 'users/anna'), {isAdmin: true}));
    await assertFails(setDoc(doc(fs, 'users/anna'), {isAdmin: true}, {merge: true}));
  });

  test('users cannot read each other, admin can read everyone', async () => {
    await assertFails(getDoc(doc(db('bert'), 'users/anna')));
    await assertSucceeds(getDoc(doc(db('admin'), 'users/anna')));
  });

  test('signed out visitors cannot read anything', async () => {
    const fs = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(fs, 'users/anna')));
    await assertFails(getDoc(doc(fs, 'classes/c1')));
  });
});

describe('classes', () => {
  test('only admin can create, edit and delete classes', async () => {
    await assertFails(setDoc(doc(db('anna'), 'classes/c2'), classDoc));
    await assertFails(updateDoc(doc(db('anna'), 'classes/c1'), {title: 'Hack'}));
    await assertFails(deleteDoc(doc(db('anna'), 'classes/c1')));

    const fs = db('admin');
    await assertSucceeds(setDoc(doc(fs, 'classes/c2'), classDoc));
    await assertSucceeds(updateDoc(doc(fs, 'classes/c2'), {title: 'Zumba Gold', spotsTotal: 30}));
    await assertSucceeds(deleteDoc(doc(fs, 'classes/c2')));
  });

  test('participants cannot change spotsBooked without a booking', async () => {
    await assertFails(updateDoc(doc(db('anna'), 'classes/c1'), {spotsBooked: 1}));
    await seed({'classes/c1': {...classDoc, spotsBooked: 2}});
    await assertFails(updateDoc(doc(db('anna'), 'classes/c1'), {spotsBooked: 0}));
    await assertFails(updateDoc(doc(db('anna'), 'classes/c1'), {spotsBooked: 1}));
  });
});

describe('bookings', () => {
  test('booking a class together with spotsBooked + 1 works', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
  });

  test('the same class cannot be booked twice', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertFails(book(db('anna'), 'anna', 'c1', 2));
  });

  test('a full class cannot be booked', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertSucceeds(book(db('bert'), 'bert', 'c1', 2));
    await seed({'users/cia': {Name: 'Cia'}});
    await assertFails(book(db('cia'), 'cia', 'c1', 3));
  });

  test('booking without incrementing spotsBooked fails', async () => {
    await assertFails(setDoc(doc(db('anna'), 'users/anna/bookings/c1'), booking('c1')));
  });

  test('booking id must match the class id', async () => {
    const fs = db('anna');
    const batch = writeBatch(fs);
    batch.update(doc(fs, 'classes/c1'), {spotsBooked: 1});
    batch.set(doc(fs, 'users/anna/bookings/other'), booking('c1'));
    await assertFails(batch.commit());
  });

  test('a user cannot book for someone else', async () => {
    const fs = db('anna');
    const batch = writeBatch(fs);
    batch.update(doc(fs, 'classes/c1'), {spotsBooked: 1});
    batch.set(doc(fs, 'users/bert/bookings/c1'), booking('c1'));
    await assertFails(batch.commit());
  });

  test('a user cannot fake the confirmation status', async () => {
    const fs = db('anna');
    const batch = writeBatch(fs);
    batch.update(doc(fs, 'classes/c1'), {spotsBooked: 1});
    batch.set(doc(fs, 'users/anna/bookings/c1'), {...booking('c1'), confirmationStatus: 'sent'});
    await assertFails(batch.commit());
  });

  test('cancelling together with spotsBooked - 1 works', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertSucceeds(cancel(db('anna'), 'anna', 'c1', 0));
  });

  test('deleting a booking without giving the spot back fails', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertFails(deleteDoc(doc(db('anna'), 'users/anna/bookings/c1')));
  });

  test('a booking for a deleted class can be removed', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertSucceeds(deleteDoc(doc(db('admin'), 'classes/c1')));
    await assertSucceeds(deleteDoc(doc(db('anna'), 'users/anna/bookings/c1')));
  });

  test('bookings cannot be edited by the client', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertFails(updateDoc(doc(db('anna'), 'users/anna/bookings/c1'), {title: 'X'}));
  });

  test('admin can remove a participant from a class', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertSucceeds(cancel(db('admin'), 'anna', 'c1', 0));
  });

  test('only admin can list all bookings of a class', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    const q = (fs) => query(collectionGroup(fs, 'bookings'), where('classId', '==', 'c1'));
    await assertSucceeds(getDocs(q(db('admin'))));
    await assertFails(getDocs(q(db('bert'))));
  });

  test('users can read their own bookings only', async () => {
    await assertSucceeds(book(db('anna'), 'anna', 'c1', 1));
    await assertSucceeds(getDoc(doc(db('anna'), 'users/anna/bookings/c1')));
    await assertFails(getDoc(doc(db('bert'), 'users/anna/bookings/c1')));
  });
});

describe('prices', () => {
  const prices = {single: 75, tenCard: 700, membership: 500, membershipTerms: '1 månads bindning'};

  test('anyone can read the prices, also without signing in', async () => {
    await seed({'settings/prices': prices});
    await assertSucceeds(getDoc(doc(env.unauthenticatedContext().firestore(), 'settings/prices')));
  });

  test('admin can change the prices', async () => {
    await assertSucceeds(setDoc(doc(db('admin'), 'settings/prices'), prices));
  });

  test('participants cannot change the prices', async () => {
    await assertFails(setDoc(doc(db('anna'), 'settings/prices'), {...prices, single: 1}));
  });

  test('prices must be whole kronor without extra fields', async () => {
    await assertFails(setDoc(doc(db('admin'), 'settings/prices'), {...prices, single: '75'}));
    await assertFails(setDoc(doc(db('admin'), 'settings/prices'), {...prices, single: -5}));
    await assertFails(setDoc(doc(db('admin'), 'settings/prices'), {...prices, extra: true}));
  });

  test('only the prices document is open', async () => {
    await assertFails(setDoc(doc(db('admin'), 'settings/other'), prices));
    await assertFails(getDoc(doc(db('anna'), 'settings/other')));
  });
});

describe('youtube videos', () => {
  test('anyone can read the video list', async () => {
    await seed({'settings/youtube': {videos: []}});
    await assertSucceeds(getDoc(doc(env.unauthenticatedContext().firestore(), 'settings/youtube')));
  });

  test('not even admin can write it from the app', async () => {
    await assertFails(setDoc(doc(db('admin'), 'settings/youtube'), {videos: []}));
  });
});

describe('passes', () => {
  test('a user can read their own clips but not others', async () => {
    await seed({'passes/anna': {clips: 5}, 'passes/bert': {clips: 2}});
    await assertSucceeds(getDoc(doc(db('anna'), 'passes/anna')));
    await assertFails(getDoc(doc(db('anna'), 'passes/bert')));
  });

  test('a user cannot give themselves clips or membership', async () => {
    await seed({'passes/anna': {clips: 0}});
    await assertFails(updateDoc(doc(db('anna'), 'passes/anna'), {clips: 10}));
    await assertFails(setDoc(doc(db('bert'), 'passes/bert'), {clips: 10}));
  });

  test('admin can add a 10-card and set membership', async () => {
    const fs = db('admin');
    await assertSucceeds(setDoc(doc(fs, 'passes/anna'), {clips: 10, membershipUntil: null}));
    await assertSucceeds(updateDoc(doc(fs, 'passes/anna'), {membershipUntil: new Date()}));
  });

  test('admin cannot set negative clips or unknown fields', async () => {
    const fs = db('admin');
    await assertFails(setDoc(doc(fs, 'passes/anna'), {clips: -1}));
    await assertFails(setDoc(doc(fs, 'passes/anna'), {clips: 1, price: 0}));
    await assertFails(setDoc(doc(fs, 'passes/anna'), {clips: 1, membershipUntil: 'forever'}));
  });

  test('a user cannot choose how their booking is paid', async () => {
    const fs = db('anna');
    const batch = writeBatch(fs);
    batch.update(doc(fs, 'classes', 'c1'), {spotsBooked: 1});
    batch.set(doc(fs, 'users', 'anna', 'bookings', 'c1'), {...booking('c1'), paidWith: 'membership'});
    await assertFails(batch.commit());
  });
});

describe('attendance', () => {
  beforeEach(async () => {
    await seed({'users/anna/bookings/c1': {...booking('c1'), paidWith: 'clip'}});
  });

  test('admin can mark a booking as attended', async () => {
    await assertSucceeds(updateDoc(doc(db('admin'), 'users/anna/bookings/c1'), {attended: true}));
  });

  test('admin cannot change anything else on the booking', async () => {
    await assertFails(updateDoc(doc(db('admin'), 'users/anna/bookings/c1'), {paidWith: 'membership'}));
    await assertFails(updateDoc(doc(db('admin'), 'users/anna/bookings/c1'), {attended: 'yes'}));
  });

  test('a user cannot mark themselves as attended', async () => {
    await assertFails(updateDoc(doc(db('anna'), 'users/anna/bookings/c1'), {attended: true}));
  });
});
