
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

process.env.GCLOUD_PROJECT = "industrial-app-dev";
process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";

const app = initializeApp({
  projectId: "industrial-app-dev",
});

const db = getFirestore(app);

const AUTH_URL =
  "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake-api-key";

const FUNCTION_URL =
  "http://127.0.0.1:5001/industrial-app-dev/us-central1/onboardWarehouseStaff";

async function main() {
  // Sign in using the local Authentication Emulator.
  const signInResponse = await fetch(AUTH_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      email: "emulator-admin@example.com",
      password: "EmulatorAdmin123!",
      returnSecureToken: true,
    }),
  });

  const signInResult = await signInResponse.json();

  if (!signInResponse.ok) {
    throw new Error(
      `Admin sign-in failed: ${JSON.stringify(signInResult)}`,
    );
  }

  console.log("Emulator administrator signed in successfully.");

  // Call the staff onboarding function.
  const functionResponse = await fetch(FUNCTION_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${signInResult.idToken}`,
    },
    body: JSON.stringify({
      data: {
        uid: "emulatorWarehouse001",
        name: "Test Warehouse Staff",
      },
    }),
  });

  const functionResult = await functionResponse.json();

  console.log("\nFunction response:");
  console.log(JSON.stringify(functionResult, null, 2));

  if (!functionResponse.ok || functionResult.error) {
    throw new Error("Staff onboarding function failed.");
  }

  // Verify the Firestore document in the local emulator.
  const userSnapshot = await db
    .collection("users")
    .doc("emulatorWarehouse001")
    .get();

  if (!userSnapshot.exists) {
    throw new Error("Staff profile was not created in Firestore.");
  }

  console.log("\nCreated Firestore staff profile:");
  console.log(JSON.stringify(userSnapshot.data(), null, 2));

  console.log("\nSUCCESS: Staff onboarding test passed.");
}

main().catch((error) => {
  console.error("\nTEST FAILED:", error.message);
  process.exitCode = 1;
});
