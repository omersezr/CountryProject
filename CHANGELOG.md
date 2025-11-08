# Changelog

All notable changes to Cüzdanım will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-11-08

### Added - Initial Release 🎉

#### Core Features
- ✅ Offline-first local storage with Isar database
- ✅ Income and expense transaction tracking
- ✅ Category-based budget management
- ✅ Monthly budget limits with progress indicators
- ✅ Recurring transactions (subscriptions, rent, etc.)
- ✅ Savings goals with smart breakdown
- ✅ Bilingual support (Turkish & English)
- ✅ Runtime language switching

#### UI/UX
- ✅ Material 3 design system
- ✅ Dashboard with monthly overview
- ✅ Beautiful charts with fl_chart
- ✅ Category pie chart
- ✅ Income vs Expense line chart
- ✅ Budget progress cards with color alerts (80% yellow, 100% red)
- ✅ Dark/Light/System theme support
- ✅ Large font mode for accessibility

#### Smart Features
- ✅ AI Budget Coach with spending insights (stub)
- ✅ Anomaly detection for unusual expenses
- ✅ Voice input for quick transaction entry (TR/EN)
- ✅ Auto-categorization based on keywords
- ✅ Smart goal recommendations

#### Reports & Export
- ✅ Monthly and custom period reports
- ✅ CSV export (all users)
- ✅ PDF export with charts (Premium)
- ✅ Share reports via email/WhatsApp
- ✅ Advanced trend analysis (Premium)

#### Notifications
- ✅ Daily expense reminders
- ✅ Budget limit alerts (80% and 100%)
- ✅ Goal achievement notifications
- ✅ Customizable reminder time

#### Security
- ✅ Biometric authentication (Fingerprint/Face ID)
- ✅ Local data encryption with Isar
- ✅ No cloud by default (privacy-first)

#### Freemium Model
- ✅ Free tier with 5 AI suggestions per month
- ✅ Premium tier with unlimited features
- ✅ 7-day free trial
- ✅ In-app paywall screen

#### Categories
- ✅ Default categories (Food, Transport, Bills, etc.)
- ✅ Custom category creation
- ✅ Color and icon customization
- ✅ Monthly spending limits per category
- ✅ Sub-categories (Premium)

#### Settings
- ✅ Language selection (TR/EN)
- ✅ Currency selection (TRY/USD/EUR/GBP)
- ✅ Theme customization
- ✅ Biometric lock toggle
- ✅ Notification preferences
- ✅ Reminder time picker

### Technical Stack
- Flutter 3.24+
- Material 3
- Provider (State Management)
- Isar 3.1+ (Local Database)
- fl_chart (Charts)
- speech_to_text (Voice Input)
- flutter_tts (Voice Output)
- local_auth (Biometric)
- flutter_local_notifications
- pdf & printing (PDF Export)
- csv (CSV Export)
- share_plus (Sharing)
- intl (Localization)

### Known Limitations
- AI features are stub implementations (TODO: OpenAI API integration)
- No RevenueCat integration yet (TODO)
- No Firestore cloud backup yet (TODO)
- No home screen widgets yet (TODO)

## [Unreleased] - Future Plans

### Planned Features
- [ ] OpenAI API integration for real AI insights
- [ ] RevenueCat for subscription management
- [ ] Firestore cloud backup and sync
- [ ] Home screen widgets
- [ ] Receipt scanning with OCR
- [ ] Bank account integration (Plaid/Yodlee)
- [ ] Bill splitting with friends
- [ ] Investment portfolio tracking
- [ ] Multi-currency with real-time exchange rates
- [ ] Wear OS / watchOS support
- [ ] Desktop app (Windows/macOS/Linux)

### Improvements
- [ ] Enhanced data visualization
- [ ] More chart types (bar, area, scatter)
- [ ] Custom report templates
- [ ] Scheduled reports via email
- [ ] Data import from other apps
- [ ] Backup to Google Drive/iCloud
- [ ] Widget customization

---

## Release Notes Format

### Added
For new features.

### Changed
For changes in existing functionality.

### Deprecated
For soon-to-be removed features.

### Removed
For now removed features.

### Fixed
For any bug fixes.

### Security
In case of vulnerabilities.

