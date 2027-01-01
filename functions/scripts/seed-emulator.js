const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore } = require("firebase-admin/firestore");

// Use local emulators only.
process.env.GCLOUD_PROJECT = "industrial-app-dev";
process.env.FIREBASE_AUTH_EMULATOR_HOST = "127.0.0.1:9099";
process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";

const app = initializeApp({
  projectId: "industrial-app-dev",
});

const auth = getAuth(app);
const db = getFirestore(app);

const accounts = [
  {
    uid: "Bu02BRk8O8b3wdHqUJK6QbRNaD33",
    email: "emulator-admin@example.com",
    password: "EmulatorAdmin123!",
    displayName: "Emulator Admin",
  },
  {
    uid: "emulatorWarehouse001",
    email: "emulator-staff@example.com",
    password: "EmulatorStaff123!",
    displayName: "Emulator Staff",
  },
];

async function ensureUser(account) {
  try {
    await auth.getUser(account.uid);

    await auth.updateUser(account.uid, {
      email: account.email,
      password: account.password,
      displayName: account.displayName,
      disabled: false,
    });

    console.log(`Updated test account: ${account.email}`);
  } catch (error) {
    if (error.code !== "auth/user-not-found") {
      throw error;
    }

    await auth.createUser(account);

    console.log(`Created test account: ${account.email}`);
  }
}

async function ensureAdminProfile() {
  const admin = accounts[0];

  const adminRef = db.collection("users").doc(admin.uid);
  const snapshot = await adminRef.get();

  if (!snapshot.exists) {
    await adminRef.set({
      uid: admin.uid,
      name: admin.displayName,
      email: admin.email,
      role: "admin",
      accountStatus: "active",
      registrationDate: new Date().toISOString(),
      phone: "",
      contactInformation: "",
    });

    console.log("Created emulator administrator profile.");
  } else {
    console.log("Administrator profile already exists.");
  }
}

async function main() {
  for (const account of accounts) {
    await ensureUser(account);
  }

  await ensureAdminProfile();

  console.log("Emulator test accounts are ready.");
}

main().catch((error) => {
  console.error("Failed to prepare emulator accounts:", error);
  process.exitCode = 1;
});