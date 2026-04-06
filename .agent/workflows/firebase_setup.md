---
description: Connect the Flutter app to Firebase using FlutterFire CLI.
---

# Firebase Connection Guide

Since you are on Windows and encountered script permission issues, follow these steps to connect your app to Firebase.

## 1. Install Tools (If not already done)
Open a terminal (Command Prompt or PowerShell) and run:
```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

## 2. Login to Firebase
Run this command to log in to your Google account:
```bash
cmd /c firebase login
```

## 3. Configure App
Run this command to fetch your projects and generate the configuration:
```bash
flutterfire configure
```
*   Select your Firebase Project (or create a new one).
*   Select the platforms (Android, iOS, Web, Windows).
*   This will automatically generate `lib/firebase_options.dart` with the correct keys.

## 4. Enable Services (Firebase Console)
Go to the [Firebase Console](https://console.firebase.google.com/):
1.  **Authentication**: Enable **Email/Password** and **Google** providers.
2.  **Firestore Database**: Create a database (test mode for now).
3.  **Storage**: Enable Storage (test mode for now).

## 5. Metadata
Once configured, your app will automatically use the correct keys from `lib/firebase_options.dart`.
