import {onCall, HttpsError} from "firebase-functions/v2/https";
import {setGlobalOptions} from "firebase-functions";
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";
import {defineSecret, defineString} from "firebase-functions/params";
import {onSchedule} from "firebase-functions/v2/scheduler";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";
import {FieldValue, Timestamp} from "firebase-admin/firestore";
import {Resend} from "resend";

admin.initializeApp();

setGlobalOptions({maxInstances: 10, region: "europe-west1"});

const RESEND_API_KEY = defineSecret("RESEND_API_KEY");
const YOUTUBE_CHANNEL_ID = defineString("YOUTUBE_CHANNEL_ID", {
  description: "YouTube-kanalens id (börjar med UC), från YouTube Studio → " +
    "Inställningar → Kanal → Avancerade inställningar",
});
const FROM_ADDRESS = "ZSquad Fitness <noreply@zsquadfitness.se>";

const ConfirmationStatus = {
  pending: "pending",
  skipped: "skipped",
  sent: "sent",
  failed: "failed",
} as const;

/** Class fields that are copied onto every booking document */
const BOOKING_COPY_FIELDS = [
  "title",
  "date",
  "time",
  "dateRaw",
  "locationName",
  "locationAddress",
  "room",
] as const;

type DocData = admin.firestore.DocumentData;

/**
 * Commits deletes or updates in batches below Firestore's 500 write limit.
 * @param {Function} apply adds one write for the given doc to the batch
 * @param {admin.firestore.QueryDocumentSnapshot[]} docs docs to write
 */
async function commitInBatches(
  apply: (
    batch: admin.firestore.WriteBatch,
    doc: admin.firestore.QueryDocumentSnapshot,
  ) => void,
  docs: admin.firestore.QueryDocumentSnapshot[],
): Promise<void> {
  const db = admin.firestore();
  for (let i = 0; i < docs.length; i += 450) {
    const batch = db.batch();
    docs.slice(i, i + 450).forEach((doc) => apply(batch, doc));
    await batch.commit();
  }
}

/**
 * Escapes text before it is placed in email HTML.
 * @param {unknown} value raw value from Firestore
 * @return {string} HTML safe text, "-" when missing
 */
function escapeHtml(value: unknown): string {
  if (value === undefined || value === null || value === "") return "-";
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

/**
 * Renders one label/value row in the class details box.
 * @param {string} label row label
 * @param {unknown} value row value
 * @return {string} HTML
 */
function detailRow(label: string, value: unknown): string {
  return `
          <div style="margin-bottom:12px;">
            <div style="font-size:12px;color:#7f8b96;
            text-transform:uppercase;letter-spacing:0.8px;">
              ${label}
            </div>
            <div style="font-size:16px;color:#ffffff;">
              ${escapeHtml(value)}
            </div>
          </div>`;
}

/**
 * Shared dark email layout with the class details.
 * @param {object} opts email texts and class data
 * @return {string} HTML
 */
function classEmailHtml(opts: {
  heading: string;
  clientName: unknown;
  intro: string;
  outro: string;
  classData: DocData;
}): string {
  const c = opts.classData;
  return `
  <div style="margin:0;padding:0;
  background-color:#0b0f14;
  font-family:Arial,Helvetica,sans-serif;color:#ffffff;">
    <div style="max-width:600px;margin:0 auto;padding:32px 20px;">
      <div style="text-align:center;margin-bottom:24px;">
        <h1 style="margin:0;font-size:28px;
        letter-spacing:0.5px;color:#9dff00;">
          ZSquad Fitness
        </h1>
        <p style="margin:8px 0 0 0;font-size:15px;color:#cfd6dd;">
          ${opts.heading}
        </p>
      </div>
      <div style="background-color:#121821;
      border:1px solid rgba(157,255,0,0.25);
      border-radius:18px;padding:24px;
      box-shadow:0 8px 24px rgba(0,0,0,0.25);">
        <p style="margin:0 0 18px 0;font-size:16px;color:#ffffff;">
          Hej ${escapeHtml(opts.clientName)}!
        </p>
        <p style="margin:0 0 20px 0;
        font-size:15px;line-height:1.6;color:#cfd6dd;">
          ${opts.intro}
        </p>
        <div style="background-color:#0f141b;
        border-radius:14px;padding:18px 16px;">
          ${detailRow("Pass", c.title)}
          ${detailRow("Datum", c.date)}
          ${detailRow("Tid", c.time)}
          ${detailRow("Plats", c.locationName)}
          ${detailRow("Adress", c.locationAddress)}
          ${detailRow("Sal", c.room)}
        </div>
        <div style="margin-top:22px;padding:14px 16px;
        border-radius:12px;
        background-color:rgba(53,222,203,0.10);
        border:1px solid rgba(53,222,203,0.25);">
          <p style="margin:0;font-size:14px;
          line-height:1.6;color:#d8fffa;">
            ${opts.outro}
          </p>
        </div>
      </div>
      <div style="text-align:center;margin-top:24px;">
        <p style="margin:0;font-size:13px;color:#7f8b96;">
          Detta är ett automatiskt skickat mejl från ZSquad Fitness.
        </p>
      </div>
    </div>
  </div>
`;
}

export const deleteUserAccountData = onCall(
  {region: "europe-west1"},
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated",
        "Login required");
    }

    const uid = request.auth.uid;
    const db = admin.firestore();

    const bookingRef = db.collection("users").doc(uid)
      .collection("bookings");
    const bookingsSnap = await bookingRef.get();

    const classCounts = new Map<string, number>();
    for (const doc of bookingsSnap.docs) {
      const classId = doc.data().classId as string | undefined;
      if (!classId) continue;
      classCounts.set(classId, (classCounts.get(classId) ?? 0) + 1);
    }

    // Only upcoming classes get their spot back, past classes keep their
    // count so the admin statistics don't change afterwards.
    const now = Timestamp.now();
    for (const [classId, count] of classCounts.entries()) {
      const classRef = db.collection("classes").doc(classId);
      await db.runTransaction(async (tx) => {
        const snap = await tx.get(classRef);
        if (!snap.exists) return;
        const dateRaw = snap.data()?.dateRaw as
          Timestamp | undefined;
        if (dateRaw && dateRaw.toMillis() < now.toMillis()) return;
        const booked = Number(snap.data()?.spotsBooked ?? 0);
        tx.update(classRef, {spotsBooked:
          Math.max(0, booked - count)});
      });
    }

    await commitInBatches((batch, doc) => batch.delete(doc.ref),
      bookingsSnap.docs);

    await db.collection("passes").doc(uid).delete();
    await db.collection("users").doc(uid).delete();

    await admin.auth().deleteUser(uid);

    return {ok: true};
  },
);

export const sendBookingConfirmation = onDocumentCreated(
  {
    document: "users/{userId}/bookings/{bookingId}",
    secrets: [RESEND_API_KEY],
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      logger.warn("No snapshot data in event.");
      return;
    }

    const booking = snapshot.data();
    const userId = event.params.userId;
    const bookingId = event.params.bookingId;

    logger.info("Booking created", {userId, bookingId, booking});

    if (!booking?.sendConfirmation) {
      logger.info("Confirmation skipped: sendConfirmation is false", {
        userId,
        bookingId,
      });
      return;
    }

    if (booking.confirmationStatus !== ConfirmationStatus.pending) {
      logger.info("Confirmation skipped: status is not pending", {
        userId,
        bookingId,
        status: booking.confirmationStatus,
      });
      return;
    }

    const userRef = admin.firestore().collection("users").doc(userId);
    const userSnap = await userRef.get();
    const userData = userSnap.data();

    const clientEmail = userData?.Email;
    const clientName = userData?.Name ?? "Z Squader";

    if (!clientEmail) {
      logger.error("Missing email for booking confirmation", {
        userId,
        bookingId,
      });

      await snapshot.ref.update({
        confirmationStatus: ConfirmationStatus.failed,
        confirmationError: "Missing client email",
      });
      return;
    }

    const resend = new Resend(RESEND_API_KEY.value());

    try {
      await resend.emails.send({
        from: FROM_ADDRESS,
        to: clientEmail,
        subject: `Bokningsbekräftelse: ${booking.title ?? "Pass"}`,
        html: classEmailHtml({
          heading: "Din bokning är bekräftad",
          clientName,
          intro: "Du är nu bokad på följande pass:",
          outro: "Tack för din bokning. Vi ses på passet!",
          classData: booking,
        }),
      });

      await snapshot.ref.update({
        confirmationStatus: ConfirmationStatus.sent,
        confirmationSentAt: FieldValue.serverTimestamp(),
        confirmationError: FieldValue.delete(),
      });

      logger.info("Booking confirmation sent", {
        userId,
        bookingId,
        clientEmail,
      });
    } catch (error) {
      logger.error("Failed to send booking confirmation", {
        userId,
        bookingId,
        error,
      });

      await snapshot.ref.update({
        confirmationStatus: ConfirmationStatus.failed,
        confirmationError: error instanceof Error ?
          error.message : "Unknown error",
      });
    }
  },
);

/**
 * When the admin deletes a class, remove every booking of it and email
 * the booked participants if the class was still upcoming.
 */
export const onClassDeleted = onDocumentDeleted(
  {
    document: "classes/{classId}",
    secrets: [RESEND_API_KEY],
  },
  async (event) => {
    const classId = event.params.classId;
    const classData = event.data?.data() ?? {};
    const db = admin.firestore();

    const bookingsSnap = await db.collectionGroup("bookings")
      .where("classId", "==", classId)
      .get();
    if (bookingsSnap.empty) return;

    await commitInBatches((batch, doc) => batch.delete(doc.ref),
      bookingsSnap.docs);
    logger.info("Removed bookings for deleted class", {
      classId,
      count: bookingsSnap.size,
    });

    const dateRaw = classData.dateRaw as Timestamp | undefined;
    if (!dateRaw || dateRaw.toMillis() < Date.now()) return;

    const resend = new Resend(RESEND_API_KEY.value());
    for (const doc of bookingsSnap.docs) {
      const userId = doc.ref.parent.parent?.id;
      if (!userId) continue;

      const userData = (await db.collection("users").doc(userId).get())
        .data();
      const clientEmail = userData?.Email;
      if (!clientEmail) continue;

      try {
        await resend.emails.send({
          from: FROM_ADDRESS,
          to: clientEmail,
          subject: `Inställt pass: ${classData.title ?? "Pass"}`,
          html: classEmailHtml({
            heading: "Ditt pass är inställt",
            clientName: userData?.Name ?? "Z Squader",
            intro: "Tyvärr har följande pass ställts in:",
            outro: "Din bokning är borttagen. " +
              "Boka gärna ett annat pass i appen!",
            classData,
          }),
        });
      } catch (error) {
        logger.error("Failed to send cancellation email", {
          classId,
          userId,
          error,
        });
      }
    }
  },
);

/**
 * Keeps the class details copied onto bookings up to date when the admin
 * edits title, date, time or location of a class.
 */
export const onClassUpdated = onDocumentUpdated(
  "classes/{classId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const changes: DocData = {};
    for (const field of BOOKING_COPY_FIELDS) {
      const oldValue = before[field];
      const newValue = after[field];
      const same = oldValue instanceof Timestamp &&
        newValue instanceof Timestamp ?
        oldValue.isEqual(newValue) :
        oldValue === newValue;
      if (!same) changes[field] = newValue ?? "";
    }
    if (Object.keys(changes).length === 0) return;

    const classId = event.params.classId;
    const bookingsSnap = await admin.firestore().collectionGroup("bookings")
      .where("classId", "==", classId)
      .get();

    await commitInBatches((batch, doc) => batch.update(doc.ref, changes),
      bookingsSnap.docs);
    logger.info("Synced class changes to bookings", {
      classId,
      fields: Object.keys(changes),
      count: bookingsSnap.size,
    });
  },
);

const PaidWith = {
  membership: "membership",
  clip: "clip",
  event: "event",
  onSite: "onSite",
} as const;

/**
 * Decides how a new booking will be paid: a membership covers every class,
 * events included, up to membershipUntil. Event classes never take clips and
 * are otherwise paid at their own price on site. Else a clip
 * if the client has more clips than upcoming bookings already counting on
 * one, and else Swish on site. The clip itself is taken by applyAttendance
 * when the admin marks the client as attended.
 */
export const applyBookingPass = onDocumentCreated(
  "users/{userId}/bookings/{bookingId}",
  async (event) => {
    const {userId, bookingId} = event.params;
    const db = admin.firestore();
    const bookingRef = event.data?.ref;
    if (!bookingRef) return;
    const classRef = db.collection("classes").doc(bookingId);
    const passRef = db.collection("passes").doc(userId);
    const clipBookings = db.collection("users").doc(userId)
      .collection("bookings").where("paidWith", "==", PaidWith.clip);

    const paidWith = await db.runTransaction(async (tx) => {
      const [bookingSnap, classSnap, passSnap, clipSnap] = await Promise.all([
        tx.get(bookingRef),
        tx.get(classRef),
        tx.get(passRef),
        tx.get(clipBookings),
      ]);
      // Retried events and bookings cancelled right away
      if (!bookingSnap.exists || bookingSnap.data()?.paidWith) return null;

      const classData = classSnap.data() ?? {};
      const pass = passSnap.data() ?? {};
      const classDate = classData.dateRaw as Timestamp | undefined;
      const membershipUntil = pass.membershipUntil as
        Timestamp | null | undefined;
      const startOfToday = new Date();
      startOfToday.setHours(0, 0, 0, 0);
      const reserved = clipSnap.docs.filter((d) => {
        const date = d.data().dateRaw as Timestamp | undefined;
        return !d.data().clipUsed &&
          (date?.toMillis() ?? 0) >= startOfToday.getTime();
      }).length;

      let result: string;
      if (membershipUntil && classDate &&
        classDate.toMillis() <= membershipUntil.toMillis()) {
        result = PaidWith.membership;
      } else if (typeof classData.eventPrice === "number") {
        result = PaidWith.event;
      } else if (Number(pass.clips ?? 0) > reserved) {
        result = PaidWith.clip;
      } else {
        result = PaidWith.onSite;
      }
      tx.update(bookingRef, {paidWith: result});
      return result;
    });
    logger.info("Booking payment set", {userId, bookingId, paidWith});
  },
);

/**
 * Takes one clip when the admin marks a client as attended at a regular
 * (non-event) class, or pays on site when the clips have run out, and gives
 * the clip back if the mark is removed.
 */
export const applyAttendance = onDocumentUpdated(
  "users/{userId}/bookings/{bookingId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    const bookingRef = event.data?.after.ref;
    if (!before || !after || !bookingRef ||
      !!before.attended === !!after.attended) return;

    const {userId, bookingId} = event.params;
    const db = admin.firestore();
    const passRef = db.collection("passes").doc(userId);
    const classRef = db.collection("classes").doc(bookingId);

    await db.runTransaction(async (tx) => {
      const [bookingSnap, passSnap, classSnap] = await Promise.all([
        tx.get(bookingRef),
        tx.get(passRef),
        tx.get(classRef),
      ]);
      const booking = bookingSnap.data();
      if (!booking) return;
      const clips = Number(passSnap.data()?.clips ?? 0);
      // Checked again here since a class can become an event after booking
      const isEvent = typeof classSnap.data()?.eventPrice === "number";
      const usesClip = !isEvent && (booking.paidWith === PaidWith.clip ||
        booking.paidWith === PaidWith.onSite);

      if (booking.attended && !booking.clipUsed && usesClip) {
        if (clips > 0) {
          tx.update(passRef, {
            clips: clips - 1,
            updatedAt: FieldValue.serverTimestamp(),
          });
          tx.update(bookingRef, {paidWith: PaidWith.clip, clipUsed: true});
        } else {
          tx.update(bookingRef, {paidWith: PaidWith.onSite});
        }
      } else if (!booking.attended && booking.clipUsed) {
        if (passSnap.exists) {
          tx.update(passRef, {
            clips: clips + 1,
            updatedAt: FieldValue.serverTimestamp(),
          });
        }
        tx.update(bookingRef, {clipUsed: false});
      }
    });
    logger.info("Attendance applied", {userId, bookingId,
      attended: !!after.attended});
  },
);

/**
 * Decodes the XML entities YouTube uses in feed titles.
 * @param {string} text Raw XML text
 * @return {string} Decoded text
 */
function decodeXml(text: string): string {
  return text
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, "\"")
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, "&");
}

/**
 * Copies the latest clips from the channel's public feed (no API key needed)
 * to settings/youtube, which the app and the website read. The feed only
 * holds the 15 newest uploads.
 */
export const syncYoutubeVideos = onSchedule(
  {schedule: "every 30 minutes", timeZone: "Europe/Stockholm"},
  async () => {
    const channelId = YOUTUBE_CHANNEL_ID.value().trim();
    if (!channelId) {
      logger.warn("YOUTUBE_CHANNEL_ID is not set");
      return;
    }
    const res = await fetch(
      "https://www.youtube.com/feeds/videos.xml?channel_id=" +
        encodeURIComponent(channelId),
    );
    if (!res.ok) {
      throw new Error(`YouTube feed returned ${res.status}`);
    }
    const xml = await res.text();
    const videos = [...xml.matchAll(/<entry>([\s\S]*?)<\/entry>/g)]
      .map(([, entry]) => ({
        id: entry.match(/<yt:videoId>([^<]+)<\/yt:videoId>/)?.[1] ?? "",
        title: decodeXml(entry.match(/<title>([^<]*)<\/title>/)?.[1] ?? ""),
        published: entry.match(/<published>([^<]+)<\/published>/)?.[1] ?? "",
      }))
      .filter((v) => v.id);

    await admin.firestore().doc("settings/youtube").set({
      videos,
      updatedAt: FieldValue.serverTimestamp(),
    });
    logger.info(`Synced ${videos.length} YouTube videos`);
  },
);
