PRODUCT REQUIREMENT DOCUMENT (PRD) - 24-HOUR MVP

Project Name

Kinnect (Local MVP Demo)

Version

MVP 1.0 (Hackathon/Demo Build)

Target Deadline

TOMORROW

Architecture

Flutter (Frontend), SQFlite (Local DB), SharedPrefs (Local Auth)

1. EXECUTIVE SUMMARY & MVP GOAL

This document outlines the scope for a 24-hour, local-only Minimum Viable Product (MVP) of the Kinnect app. The primary goal is to demonstrate the core user flow and value proposition to stakeholders tomorrow.

Since cloud backend (Firebase) and real on-device AI training are out of scope for a 24-hour turnaround, this MVP will rely on local databases (sqflite), local file storage for media, and "Wizard of Oz" (mocked) interactions for complex AI features to simulate the intended final experience.

2. TECHNICAL ARCHITECTURE (MVP RESTRICTIONS)

Framework: Flutter (Dart).

Database: sqflite (for storing user profiles, medication schedules, and memory text).

Storage: Local device file system (via path_provider for saving photos and audio).

Authentication: Local only. A simple landing page to select "Enter as Caregiver" or "Enter as Patient" (saved in SharedPreferences).

Notifications: flutter_local_notifications to simulate scheduled alarms, or simply a "Trigger Demo Alarm" button for the presentation.

3. FUNCTIONAL REQUIREMENTS (MVP SCOPE)

3.1 Core Navigation & "Local Auth"

ID

Feature

MVP Implementation

AUTH-1

Role Selector

First screen shows two massive buttons: "Caregiver Mode" and "Patient Mode". Bypasses real auth entirely.

AUTH-2

Mode Locking

To switch from Patient back to Caregiver, the user must tap a hidden button (e.g., tap the logo 5 times) and enter a hardcoded 4-digit PIN (e.g., 1234).

3.2 Caregiver Dashboard (The Setup Mode)

This is where you populate the local database for the demo.

ID

Feature

MVP Implementation

CG-1

Add Memory Photo

Pick a photo from the local gallery, type a description ("This is John at the beach in 2010"). Save path and text to sqflite.

CG-2

Add Medication

Form to enter: Med Name, Time, and take a quick photo of the pill. Saved locally.

CG-3

Voice Recording (Optional/Bonus)

If time permits: use record package to record a 5-second audio file ("Time for your pills, mom"). Save locally. If no time, use flutter_tts for everything.

3.3 Patient App - Mild Stage (The Interactive Demo)

This demonstrates how the patient uses the app.

ID

Feature

MVP Implementation

PT-1

Memory Feed

A horizontal scrolling list of the photos added in CG-1.

PT-2

Read Memory (TTS)

Tapping a photo triggers flutter_tts (Text-to-Speech) to read the description aloud out of the local database.

PT-3

Mock "Who is This?" (AI Demo)

A "Scan Face" button opens the camera preview (camera package). Show a fake scanning animation for 3 seconds, then hardcode flutter_tts to say: "This is your son, David." (Smoke & mirrors for the pitch).

3.4 Patient App - Extreme Stage (The Safety Demo)

Demonstrates passive safety features.

ID

Feature

MVP Implementation

PT-4

SOS Button

A massive red button that uses url_launcher to execute tel:1234567890.

PT-5

Safe-Return QR

A static UI page with a generated QR code (qr_flutter package) encoding the caregiver's phone number. "If found, please scan."

PT-6

Demo Alarm Trigger

Instead of background schedulers (which are hard to debug in 24 hours), put a hidden "Demo Pill Alarm" button on the screen. Tapping it shows the Medication Photo (CG-2) and uses TTS to say "Time to take your medication."

4. RECOMMENDED FLUTTER PACKAGES FOR SPEED

To build this overnight, rely heavily on these pre-built packages:

sqflite & path_provider: For all local data and file path saving.

shared_preferences: To remember if the app is in Caregiver or Patient mode.

flutter_tts: Crucial. Replaces the need to handle complex audio recordings if you run out of time. Just make the phone speak text strings.

image_picker: Easiest way to get photos for the memory and pill features.

camera: Just to show a live feed for the mock AI feature.

url_launcher: For the SOS phone call button.

qr_flutter: Instantly generates the Safe-Return QR code from a string.

5. THE PITCH / DEMO SCRIPT (How to present this tomorrow)

When showing this to your professors or judges, follow this exact flow on a single phone or emulator:

The Setup: Open the app. Say, "Because Kinnect is a cohesive ecosystem, it starts with the Caregiver." Tap Caregiver Mode.

Data Entry: Quickly add a photo of a team member and write "This is my grandson, Alex." Add a mock medication called "Aspirin".

The Handoff: Say, "Now, we lock the app and hand it to the patient." Switch to Patient Mode. Show how the UI is incredibly simplified, high-contrast, and has no complex menus.

Cognitive Support (Mild): Tap the photo. Let the device's TTS read the memory out loud.

The "AI" Magic: Tap the "Who is this?" button. Point the camera at a team member. Let the 3-second fake delay run, and let the TTS say "This is your son". (Explicitly state to the audience: "In our final build, this connects to an on-device TFLite model, but this demonstrates the UX.")

Safety First (Extreme): Show the massive SOS button. Finally, trigger the "Safe-Return QR" screen to show how a stranger can help a wandering patient without unlocking the phone.