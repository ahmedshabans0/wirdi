<!--
[Sync Impact Report]
- Version change: N/A -> 1.0.0
- List of modified principles:
  - [PRINCIPLE_1_NAME] -> I. Islamic User Experience (UX)
  - [PRINCIPLE_2_NAME] -> II. Offline-First Performance
  - [PRINCIPLE_3_NAME] -> III. Clean & Testable Architecture
  - [PRINCIPLE_4_NAME] -> IV. Quranic Trust & Accuracy
  - [PRINCIPLE_5_NAME] -> V. Privacy-by-Default
- Added sections: Core Principles, Governance
- Removed sections: Placeholder comments
- Templates requiring updates (✅ updated / ⚠ pending):
  - .specify/templates/plan-template.md (✅ updated)
  - .specify/templates/spec-template.md (✅ updated)
  - .specify/templates/tasks-template.md (✅ updated)
- Follow-up TODOs: None
-->

# Wirdi App (مشروع وِردي) Constitution

## Core Principles

### I. Islamic User Experience (UX)
The application must prioritize a premium Islamic user experience. This includes using specialized typography (e.g., Amiri Quran for text, Cairo for UI), supporting Right-to-Left (RTL) layouts natively, and providing culturally resonant feedback (e.g., haptic vibration for dhikr counts). All UI elements must feel high-end and respectful of the religious context.

### II. Offline-First Performance
User accessibility must not depend on internet connectivity. All core features—Quran reading, Azkar, and personal logs—must function seamlessly offline. Audio assets and data should be cached or stored locally using optimized formats to ensure instant loading and zero-latency interactions.

### III. Clean & Testable Architecture
To maintain a cross-platform codebase (Android, iOS, Web, Desktop), we strictly follow Clean Architecture principles. Business logic (Domain) must be decoupled from UI (Presentation) and Data sources. Every feature must be independently testable through unit and widget tests.

### IV. Quranic Trust & Accuracy (NON-NEGOTIABLE)
The integrity of the Holy Quran is our highest priority. There is zero tolerance for errors in Uthmanic text representation, diacritics, or recitation synchronization. All Quranic data must be sourced from verified repositories and validated against standard Mushaf configurations.

### V. Privacy-by-Default
We respect user privacy above all else. User progress, spiritual logs, and personal settings must remain on the local device by default. No personal data should be transmitted to external servers without explicit, informed consent. We avoid all unnecessary tracking and telemetry.

## Governance

### Amendment Procedure
1. Any principle change or addition requires a formal update to this constitution.
2. Changes must be documented in the Sync Impact Report at the top of this file.
3. The `CONSTITUTION_VERSION` must be incremented following Semantic Versioning (SemVer) rules.
4. All dependent templates (`spec.md`, `plan.md`, `tasks.md`) must be reviewed for alignment after an amendment.

### Versioning Policy
- **MAJOR**: Backward-incompatible governance changes or principle removals.
- **MINOR**: New principles or material expansions to existing ones.
- **PATCH**: Wording clarifications, typo fixes, or non-semantic refinements.

### Compliance Review
Every new feature (via `/speckit.specify`) and implementation plan (via `/speckit.plan`) must include a "Constitution Check" to ensure alignment with these core principles. Violations are considered critical blockers unless explicitly justified and approved.

**Version**: 1.0.0 | **Ratified**: 2026-03-05 | **Last Amended**: 2026-03-05
