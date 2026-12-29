// Fills the local Firebase emulators with test users, classes and bookings.
// Start the emulators first: firebase emulators:start --only auth,firestore --project zsquadfitness
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore, Timestamp, FieldValue} from 'firebase-admin/firestore';

initializeApp({projectId: 'zsquadfitness'});
const auth = getAuth();
const db = getFirestore();

const users = [
  {uid: 'admin', email: 'admin@test.se', name: 'Frida', phone: '0701234567', isAdmin: true},
  {uid: 'anna', email: 'anna@test.se', name: 'Anna Andersson', phone: '0702345678'},
  {uid: 'bert', email: 'bert@test.se', name: 'Bert Berg', phone: '0703456789'},
  {uid: 'cia', email: 'cia@test.se', name: 'Cia Carlsson', phone: '0704567890'},
];

const dayName = (d) => {
  const s = d.toLocaleDateString('sv-SE', {weekday: 'long', day: 'numeric', month: 'long'});
  return s[0].toUpperCase() + s.slice(1);
};

function classAt(daysFromToday, hour) {
  const d = new Date();
  d.setHours(hour, 0, 0, 0);
  d.setDate(d.getDate() + daysFromToday);
  const pad = (n) => String(n).padStart(2, '0');
  return {
    title: 'Zumba',
    date: dayName(d),
    time: `${pad(hour)}.00 - ${pad(hour + 1)}.00`,
    dateRaw: Timestamp.fromDate(d),
    spotsTotal: 25,
    spotsBooked: 0,
    locationName: 'POP Studios, K7 Stenby',
    locationAddress: 'Kraftlinjegatan 4, Västerås',
    room: '2',
    priceSingle: '65:-',
    price10Card: '585:-',
    description: '60 minuter glädjefylld dansträningspass med rytmer från hela världen.',
    createdAt: FieldValue.serverTimestamp(),
  };
}

for (const u of users) {
  await auth.createUser({uid: u.uid, email: u.email, password: 'test1234', displayName: u.name})
    .catch((e) => { if (e.code !== 'auth/uid-already-exists') throw e; });
  await db.doc(`users/${u.uid}`).set({
    Name: u.name, Email: u.email, Phone: u.phone, Id: u.uid,
    createdAt: FieldValue.serverTimestamp(),
    ...(u.isAdmin ? {isAdmin: true} : {}),
  });
}

// Classes on Wednesdays and Sundays from 8 weeks back to 4 weeks ahead
const today = new Date();
const offsets = [];
for (let day = -56; day <= 28; day++) {
  const d = new Date(today);
  d.setDate(d.getDate() + day);
  if (d.getDay() === 3) offsets.push([day, 18]);
  if (d.getDay() === 0) offsets.push([day, 10]);
}
offsets.push([2, 17]);

const participants = ['anna', 'bert', 'cia'];
let i = 0;
for (const [day, hour] of offsets) {
  const data = classAt(day, hour);
  if (day === 2) data.title = 'Zumba Gold';
  const ref = db.collection('classes').doc();
  const booked = participants.filter((_, p) => (i + p) % 2 === 0 || day < 0);
  const extra = day < 0 ? 8 + (i % 7) : 3 + (i % 5);
  data.spotsBooked = booked.length + extra;
  await ref.set(data);
  for (const uid of booked) {
    await db.doc(`users/${uid}/bookings/${ref.id}`).set({
      classId: ref.id,
      title: data.title, date: data.date, time: data.time, dateRaw: data.dateRaw,
      locationName: data.locationName, locationAddress: data.locationAddress, room: data.room,
      sendConfirmation: false, confirmationStatus: 'skipped',
      bookedAt: FieldValue.serverTimestamp(),
    });
  }
  i++;
}

console.log(`Seeded ${users.length} users and ${offsets.length} classes. Password: test1234`);
