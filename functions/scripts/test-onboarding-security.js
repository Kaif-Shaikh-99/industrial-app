
const AUTH_URL =
  "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake-api-key";

const FUNCTION_URL =
  "http://127.0.0.1:5001/industrial-app-dev/us-central1/onboardWarehouseStaff";

async function signIn(email, password) {
  const response = await fetch(AUTH_URL, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      email,
      password,
      returnSecureToken: true,
    }),
  });

  const result = await response.json();

  if (!response.ok) {
    throw new Error(`Sign-in failed: ${JSON.stringify(result)}`);
  }

  return result.idToken;
}

async function callOnboarding(token, uid, name) {
  const response = await fetch(FUNCTION_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({
      data: { uid, name },
    }),
  });

  return {
    status: response.status,
    body: await response.json(),
  };
}

async function main() {
  // Test 1: A warehouse staff account cannot onboard another user.
  const staffToken = await signIn(
    "emulator-staff@example.com",
    "EmulatorStaff123!",
  );

  const unauthorized = await callOnboarding(
    staffToken,
    "emulatorWarehouse001",
    "Unauthorized Test",
  );

  console.log("Test 1 - Non-admin access:");
  console.log(JSON.stringify(unauthorized, null, 2));

  if (unauthorized.body.error?.status !== "PERMISSION_DENIED") {
    throw new Error("Non-admin security test failed.");
  }

  console.log("PASS: Non-admin access rejected.");

  // Test 2: Administrator cannot overwrite an existing profile.
  const adminToken = await signIn(
    "emulator-admin@example.com",
    "EmulatorAdmin123!",
  );

  const duplicate = await callOnboarding(
    adminToken,
    "emulatorWarehouse001",
    "Replacement Name",
  );

  console.log("\nTest 2 - Duplicate profile:");
  console.log(JSON.stringify(duplicate, null, 2));

  if (duplicate.body.error?.status !== "ALREADY_EXISTS") {
    throw new Error("Duplicate-profile security test failed.");
  }

  console.log("PASS: Existing profile protected.");

  console.log("\nSUCCESS: Both security tests passed.");
}

main().catch((error) => {
  console.error("\nSECURITY TEST FAILED:", error.message);
  process.exitCode = 1;
});
