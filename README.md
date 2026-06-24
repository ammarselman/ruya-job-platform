# Ru'ya Job Platform

Ru'ya is a Flutter mobile application for job opportunities, CV management, employer job posting, applications tracking, and admin moderation.

The app allows users to browse available opportunities, apply to jobs, manage their profile and CV, while employers can publish jobs and review applicants. Admins can verify job posts, manage reports, and handle privacy requests.

## Features

### General

* Splash screen with animated intro
* Liquid swipe onboarding screens
* Modern glass-style login and signup screens
* Role-based navigation
* Session persistence using local storage
* API-based architecture with PHP backend support

### Authentication

* Login with email and password
* Signup with:

  * Name
  * Email
  * Phone number
  * Password
  * Role selection
* Forgot password flow

  * Request reset code
  * Verify OTP
  * Reset password
* User session saving using GetStorage

### User Features

* View available job opportunities
* Search jobs by title, skill, or keyword
* Filter jobs by:

  * Remote
  * Paid
  * Internship
  * Entry-level job
* View job details
* View job images
* View useful external links
* View job location on map
* Apply to job opportunities
* Track submitted applications
* View application status

### Profile and CV

* View and edit personal profile
* Update:

  * Full name
  * Email
  * Phone
  * Skills
  * Education
* Upload CV as PDF
* Generate CV through backend API
* Download generated CV
* Open CV links externally

### Employer Features

* Employer dashboard
* View employer job posts
* Create new job opportunity
* Edit job opportunity
* Delete job opportunity
* View applicants for each job
* Search applicants
* Update application status

  * Pending
  * Review
  * Interview
  * Accepted
  * Rejected

### Admin Features

* Admin dashboard
* Job verification queue
* Review pending job posts
* Approve or reject job posts
* View user reports
* Resolve, dismiss, or remove reported content
* Manage privacy requests

  * Data export requests
  * Account deletion requests

### Privacy

* User can request data export
* User can request account deletion
* Admin can review privacy requests
* Admin can approve, deny, or complete requests
* Export download link support

## Tech Stack

* Flutter
* Dart
* GetX for state management, routing, and dependency injection
* GetStorage for local session storage
* HTTP package for API communication
* File Picker for CV PDF upload
* URL Launcher for opening external links
* Cached Network Image for loading job images
* Flutter Map for map display
* LatLong2 for map coordinates
* Lottie animations
* Liquid Swipe onboarding

## Project Structure

```text
lib/
├── core/
│   ├── bindings/
│   ├── config/
│   ├── http/
│   ├── routes/
│   ├── session/
│   └── theme/
│
├── data/
│   └── api/
│       ├── admin_api.dart
│       ├── api_paths.dart
│       ├── applications_api.dart
│       ├── auth_api.dart
│       ├── employer_jobs_api.dart
│       ├── jobs_api.dart
│       ├── privacy_api.dart
│       └── profile_api.dart
│
├── modules/
│   ├── admin/
│   ├── applications/
│   ├── auth/
│   ├── employer/
│   ├── home/
│   ├── onboarding/
│   ├── privacy/
│   ├── profile/
│   └── splash/
│
└── main.dart
```

## Main Screens

### Auth

* Login Screen
* Signup Screen
* Forgot Password Screen
* OTP Verification Screen
* Reset Password Screen

### User

* Home Screen
* Job Details Screen
* Applications Screen
* Profile Screen
* Privacy Requests Screen

### Employer

* Employer Jobs Screen
* Job Form Screen
* Employer Applicants Screen

### Admin

* Admin Hub Screen
* Verification Queue Screen
* Reports Screen
* Privacy Requests Management Screen

## API Configuration

The API base URL is configured in:

```text
lib/core/config/app_config.dart
```

Current example:

```dart
static const String baseUrl = 'http://192.168.1.102:8000/api/';
```

Before running the app with a real backend, update the `baseUrl` to your backend API URL.

For Android emulator, you can use:

```dart
http://10.0.2.2:8000/api/
```

For iOS simulator, you can use:

```dart
http://127.0.0.1:8000/api/
```

For a real device, use your local network IP or deployed server URL.

## API Endpoints

The main API paths are defined in:

```text
lib/data/api/api_paths.dart
```

### Auth

```text
auth/login
auth/signup
auth/forgot-password
auth/verify-otp
auth/reset-password
```

### Jobs

```text
jobs
jobs/{id}
```

### Applications

```text
applications
applications/{id}
applications/{id}/status
```

### Profile

```text
profile
profile/{userId}/cv
cv/generate/{userId}
cv/{userId}/download
```

### Employer

```text
employer/jobs
employer/jobs/{id}
employer/jobs/{jobId}/applications
```

### Admin

```text
admin/verify/queue
admin/verify/jobs/{id}
admin/verify/jobs/{id}/action
admin/reports
admin/reports/{id}
admin/reports/{id}/action
```

### Privacy

```text
privacy/requests
privacy/requests/{id}
privacy/requests/{id}/action
privacy/exports/{requestId}/download
```

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/ruya-job-platform.git
```

### 2. Open the project

```bash
cd ruya-job-platform
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the app

```bash
flutter run
```

## Important Notes

* Update the backend API URL before testing with a real server.
* Local IP addresses such as `192.168.x.x` work only on the same network.
* Do not upload keystore files, API secrets, `.env` files, or private credentials to GitHub.
* Make sure all assets used in onboarding and animations are listed correctly in `pubspec.yaml`.
* The app depends on backend API responses for jobs, applications, profile, admin actions, and privacy requests.

## Author

Developed by Ammar Sleman.
