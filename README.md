# Industrial App

An industrial application featuring a Flutter mobile client, React administration scaffold, Firebase Authentication, Cloud Firestore and Firebase Cloud Functions.

## Technology Stack

- Flutter and Dart
- Riverpod
- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Functions
- Firebase Emulator Suite
- Hive and Dio
- React, Vite and Tailwind CSS

## Project Structure

| Directory | Description |
|---|---|
| `mobile/` | Flutter mobile application |
| `app-admin/` | React administration application scaffold |
| `functions/` | Firebase Cloud Functions and local testing scripts |

## Week 0 — Project Setup

- Flutter project architecture
- Industrial application theme
- API service configuration
- Local storage initialization
- React administration scaffold

## Week 1 — Authentication and Role-Based Dashboards

- Customer registration and login
- Password reset and logout
- Authentication session restoration
- Admin, Customer and Warehouse Staff dashboards
- Role-based navigation
- Firebase Authentication and Firestore integration
- Account status restrictions

## Week 2 — User Management and Trade Profiles

- Customer and staff directories
- Search and account status filters
- User detail views
- Account activation and suspension
- Staff role assignment
- Staff onboarding through a Firebase callable function
- Personal profile management
- Trade profile management
- Australian Business Number (ABN) checksum validation in the mobile application
- Trade profile completion status
- Active customer and staff dashboard counts
- Loading, empty, error and refresh states
- Firestore security rules
- Initial administrator protection

## Security

- Public registration is restricted to customer accounts.
- Users cannot change their own role or account status.
- Administrative operations are restricted to the authorized administrator.
- Suspended users are blocked from protected application functionality.
- Staff onboarding validates the administrator and existing Authentication account on the server.
- Duplicate staff profiles are rejected.

## Development

The `develop` branch is used as the integration branch. Features are implemented in separate branches and submitted through pull requests.

## Firebase Configuration

The mobile application uses the configured Firebase project by default.

Local Firebase Emulator support is available for development and integration testing. Emulator mode must be explicitly enabled.

See `mobile/README.md` for setup and execution instructions.

## Testing

Week 2 testing included:

- Flutter static analysis
- Physical Android device testing
- Firebase Emulator integration testing
- Staff onboarding backend testing
- Unauthorized access rejection
- Duplicate profile protection
- Account suspension and reactivation
- Role-based access restrictions
- Nine end-to-end staff onboarding checks
- Eleven final security and negative checks

### Automated Flutter Test Results

| Test Category | Passed |
|---|---:|
| Authentication widget tests | 2/2 |
| User model tests | 10/10 |
| ABN validation tests | 7/7 |
| Trade profile tests | 9/9 |
| Total | 28/28 |

- Flutter static analysis: No issues found.
- Debug APK build: Successful.
- Physical Android device testing: Successful.
- Production Firebase authentication: Verified.
- Firebase Emulator integration: Verified.

## Deployment Status

Firebase Authentication and Firestore are configured for the development Firebase project.

The staff onboarding Cloud Function has been implemented and tested using the local Firebase Emulator Suite. It has not been deployed to production.

Existing customer-to-warehouse role assignment remains available through the configured Firebase project. Authentication-only staff onboarding is currently restricted to local development mode.