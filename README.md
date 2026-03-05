# Wirdi App (وِردي)

A premium, offline-first Islamic application built with Flutter to help users manage their spiritual journey (Quran, Azkar, and Progress).

## Core Principles

This project is governed by the [Project Constitution](.specify/memory/constitution.md). Key principles include:

1. **Islamic UX**: Premium typography (Amiri Quran/Cairo) and native RTL support.
2. **Offline-First**: Instant access to Quran, Azkar, and logs without internet dependency.
3. **Clean Architecture**: Decoupled, modular, and independently testable across platforms.
4. **Quranic Integrity**: Zero-tolerance policy for errors in text or audio synchronization.
5. **Private-by-Default**: User data and logs stay on the device.

## Features

- **Mushaf Screen**: Uthmanic text with verse-by-verse highlighting.
- **Audio System**: High-quality recitation with 10+ world-renowned Qaris.
- **Azkar System**: Interactive dhikr counter with haptic feedback.
- **My Log**: Spiritual progress tracking and visual analytics (in development).

## Tech Stack

- **Framework**: Flutter (Android, iOS, Web, Desktop)
- **State Management**: Reactive UI (expanding to Bloc/Riverpod for scale)
- **Audio**: `just_audio`
- **Data**: Verified Quranic text (`quran`) and local JSON storage.

## Getting Started

1. Ensure you have the Flutter SDK installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch on your preferred device.

---
*Powered by Spec-Driven Development via SpecKit.*
