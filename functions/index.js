
const { setGlobalOptions } = require("firebase-functions");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore } = require("firebase-admin/firestore");
const logger = require("firebase-functions/logger");

initializeApp();

setGlobalOptions({ maxInstances: 10 });

// Only this original administrator can onboard staff.
const INITIAL_ADMIN_UID = "Bu02BRk8O8b3wdHqUJK6QbRNaD33";

exports.onboardWarehouseStaff = onCall(async (request) => {
  // 1. Verify caller authentication.
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "You must be signed in to onboard staff.",
    );
  }

  // 2. Verify the exact initial administrator UID.
  if (request.auth.uid !== INITIAL_ADMIN_UID) {
    throw new HttpsError(
      "permission-denied",
      "Only the initial administrator can onboard staff.",
    );
  }

  const { uid, name } = request.data || {};

  // 3. Validate input.
  if (
    typeof uid !== "string" ||
    uid.trim().length === 0 ||
    typeof name !== "string" ||
    name.trim().length < 2 ||
    name.trim().length > 100
  ) {
    throw new HttpsError(
      "invalid-argument",
      "A valid user UID and name are required.",
    );
  }

  const targetUid = uid.trim();
  const staffName = name.trim();

  // 4. Prevent onboarding the administrator as staff.
  if (targetUid === INITIAL_ADMIN_UID) {
    throw new HttpsError(
      "permission-denied",
      "The initial administrator cannot be onboarded as staff.",
    );
  }

  try {
    // 5. Confirm that the target already exists in Firebase Authentication.
    const authRecord = await getAuth().getUser(targetUid);

    if (authRecord.disabled) {
      throw new HttpsError(
        "failed-precondition",
        "This Authentication account is disabled.",
      );
    }

    if (!authRecord.email) {
      throw new HttpsError(
        "failed-precondition",
        "The Authentication account must have an email address.",
      );
    }

    const db = getFirestore();
    const userRef = db.collection("users").doc(targetUid);

    // 6. Create a staff profile only if one does not already exist.
    await db.runTransaction(async (transaction) => {
      const userSnapshot = await transaction.get(userRef);

      if (userSnapshot.exists) {
        throw new HttpsError(
          "already-exists",
          "This user already has a Firestore profile.",
        );
      }

      transaction.create(userRef, {
        uid: targetUid,
        name: staffName,
        email: authRecord.email,
        role: "warehouse",
        accountStatus: "active",
        registrationDate: new Date().toISOString(),
        phone: authRecord.phoneNumber || "",
        contactInformation: "",
      });
    });

    logger.info("Warehouse staff profile created.", {
      uid: targetUid,
    });

    return {
      success: true,
      message: "Warehouse staff onboarded successfully.",
      uid: targetUid,
      role: "warehouse",
    };
  } catch (error) {
    if (error instanceof HttpsError) {
      throw error;
    }

    if (error.code === "auth/user-not-found") {
      throw new HttpsError(
        "not-found",
        "No Firebase Authentication account exists for this UID.",
      );
    }

    logger.error("Staff onboarding failed.", error);

    throw new HttpsError(
      "internal",
      "Unable to onboard staff. Please try again.",
    );
  }
});
