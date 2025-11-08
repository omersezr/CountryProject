# 💰 Cüzdanım - Personal Finance Management App

**Offline-first, AI-powered budget tracking for iOS & Android**

[![Flutter](https://img.shields.io/badge/Flutter-3.24+-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Status](https://img.shields.io/badge/Status-Pre--Release-orange.svg)]()

---

## 🎯 Overview

**Cüzdanım** is a modern personal finance and budget management app built with Flutter. Track your income, expenses, set budget limits, monitor goals, and get AI-powered insights — all while keeping your data secure and offline-first.

### Key Features

✨ **Offline-First Design**  
- All data stored locally with encrypted Isar database
- No internet required for core functionality
- Optional cloud backup with Firebase Firestore

📊 **Visual Budget Management**  
- Category-based monthly budgets with visual limits
- Color-coded charts (Pie, Bar, Line)
- Month-over-month trend analysis
- PDF/CSV export for sharing

🤖 **AI Budget Coach**  
- Heuristic-based spending insights
- Anomaly detection (IQR method)
- Smart budget suggestions
- Voice-enabled transaction entry

🌍 **Bilingual Support**  
- Turkish (TR) & English (EN)
- Runtime language switching
- Multi-currency support (TRY, USD, EUR, GBP)

💎 **Freemium Model**  
- Free tier with ads (Google AdMob)
- Premium: Ad-free, unlimited AI, cloud backup
- 7-day free trial

🔐 **Security & Privacy**  
- Biometric authentication
- Encrypted local storage
- GDPR & KVKK compliant
- No data sharing by default

---

## 📱 Screenshots

*(Coming soon - Add screenshots here)*

---

## 🚀 Getting Started

### Prerequisites

- Flutter 3.24 or higher
- Dart 3.5+
- Android Studio / Xcode
- AdMob account (for ads)
- OpenAI API key (optional, for AI features)

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/cuzdanim.git
cd cuzdanim

# Install dependencies
flutter pub get

# Generate Isar schemas
dart run build_runner build

# Create environment file
cp .env.example .env
# Edit .env and add your API keys

# Run the app
flutter run
```

### Setup Scripts

**Windows:**
```bash
.\scripts\setup.bat
```

**Linux/macOS:**
```bash
chmod +x scripts/setup.sh
./scripts/setup.sh
```

---

## 🏗️ Architecture

```
lib/
├── config/          # App configuration
│   └── admin_config.dart
├── data/            # Data layer
│   ├── isar_service.dart
│   ├── transaction_repository.dart
│   ├── category_repository.dart
│   ├── goal_repository.dart
│   └── settings_repository.dart
├── models/          # Isar models
│   ├── transaction.dart
│   ├── category.dart
│   ├── goal.dart
│   ├── investment.dart
│   └── app_settings.dart
├── providers/       # State management
│   └── app_state.dart
├── services/        # Business logic
│   ├── ad_service.dart
│   ├── ai_service.dart
│   ├── analytics_service.dart
│   ├── csv_service.dart
│   ├── currency_service.dart
│   ├── insight_service.dart
│   ├── ml_analytics_service.dart
│   ├── notification_service.dart
│   ├── ocr_service.dart
│   ├── pdf_service.dart
│   ├── voice_parse.dart
│   └── voice_service.dart
├── l10n/            # Localization
│   └── strings.dart
└── ui/              # UI layer
    ├── screens/
    │   ├── admin/
    │   │   └── admin_dashboard_screen.dart
    │   ├── onboarding/
    │   │   └── onboarding_screen.dart
    │   ├── dashboard_screen.dart
    │   ├── add_transaction_screen.dart
    │   ├── reports_screen.dart
    │   ├── goals_screen.dart
    │   ├── categories_screen.dart
    │   ├── settings_screen.dart
    │   ├── paywall_screen.dart
    │   ├── recurring_transactions_screen.dart
    │   ├── investments_screen.dart
    │   ├── analytics_screen.dart
    │   └── receipt_scanner_screen.dart
    └── widgets/
        ├── ad_banner_widget.dart
        ├── budget_bar.dart
        ├── budget_progress_card.dart
        ├── consent_dialog.dart
        └── transaction_list_item.dart
```

### Tech Stack

- **Framework:** Flutter 3.24+
- **State Management:** Provider
- **Database:** Isar (local, encrypted)
- **Charts:** fl_chart
- **Monetization:** Google AdMob
- **AI:** OpenAI API (stubbed)
- **Notifications:** flutter_local_notifications
- **Voice:** speech_to_text, flutter_tts
- **Security:** local_auth
- **Export:** pdf, printing, share_plus

---

## 🔑 Environment Variables

Create a `.env` file in the project root:

```env
# OpenAI API (for AI Budget Coach)
OPENAI_API_KEY=sk-your-api-key-here

# Google AdMob (Android)
GOOGLE_ADMOB_ANDROID_APP_ID=ca-app-pub-XXXXXXXX~YYYYYY
GOOGLE_ADMOB_ANDROID_BANNER=ca-app-pub-XXXXXXXX/YYYYYY
GOOGLE_ADMOB_ANDROID_INTERSTITIAL=ca-app-pub-XXXXXXXX/YYYYYY
GOOGLE_ADMOB_ANDROID_REWARDED=ca-app-pub-XXXXXXXX/YYYYYY

# Google AdMob (iOS)
GOOGLE_ADMOB_IOS_APP_ID=ca-app-pub-XXXXXXXX~YYYYYY
GOOGLE_ADMOB_IOS_BANNER=ca-app-pub-XXXXXXXX/YYYYYY
GOOGLE_ADMOB_IOS_INTERSTITIAL=ca-app-pub-XXXXXXXX/YYYYYY
GOOGLE_ADMOB_IOS_REWARDED=ca-app-pub-XXXXXXXX/YYYYYY

# Firebase (Optional)
FIREBASE_API_KEY=AIzaSy...
FIREBASE_PROJECT_ID=your-project-id

# RevenueCat (Optional)
REVENUECAT_PUBLIC_API_KEY=your-revenuecat-key

# Environment
ENVIRONMENT=dev
```

---

## 💰 Monetization

### Free Tier
- ✅ Core features (transactions, budgets, goals)
- ✅ Basic charts and reports
- ✅ 5 AI suggestions per month
- ⚠️ Banner ads (bottom of screen)
- ⚠️ Interstitial ads (every 3rd action)
- ⚠️ Limited exports (CSV only)

### Premium Tier (₺49.99/month or ₺399.99/year)
- ✨ Ad-free experience
- ✨ Unlimited AI suggestions
- ✨ Advanced analytics
- ✨ PDF export
- ✨ Cloud backup (Firebase)
- ✨ Custom themes
- ✨ Priority support

**7-day free trial** included!

---

## 👑 Admin Features

Access admin dashboard by:
1. Adding your email to `lib/config/admin_config.dart`
2. Tapping version number 7 times in Settings > About
3. Entering admin password

**Admin Dashboard includes:**
- Ad performance metrics (impressions, CTR, eCPM)
- Revenue estimation
- User statistics
- System information
- CSV export

---

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widgets/

# Run integration tests
flutter test integration_test/
```

---

## 📦 Build & Release

### Android (APK)
```bash
flutter build apk --release
```

### Android (App Bundle)
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

---

## 📚 Documentation

**Pre-Release:**
- [FINAL_REVIEW.md](docs/FINAL_REVIEW.md) - Pre-release checklist
- [RELEASE_CHECKLIST_SUMMARY.md](docs/RELEASE_CHECKLIST_SUMMARY.md) - Completion status
- [NEW_FEATURES_SUMMARY.md](docs/NEW_FEATURES_SUMMARY.md) - Recent additions

**Security:** 🔐
- [SECURITY_HARDENING.md](docs/SECURITY_HARDENING.md) - **Production security guide**
- [RELEASE_SECURITY_CHECKLIST.md](docs/RELEASE_SECURITY_CHECKLIST.md) - **Security audit checklist**
- [SECURITY_LAUNCH_CHECKLIST.md](docs/SECURITY_LAUNCH_CHECKLIST.md) - **Critical P0 security tasks**

**Legal:**
- [PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md) - Privacy policy (TR + EN)
- [TERMS_OF_SERVICE.md](docs/TERMS_OF_SERVICE.md) - Terms of service (TR + EN)

**Development:**
- [FEATURES_CHECKLIST.md](FEATURES_CHECKLIST.md) - Full feature list (257 features)
- [ARCHITECTURE.md](ARCHITECTURE.md) - Architecture details
- [SETUP_GUIDE.md](SETUP_GUIDE.md) - Detailed setup guide
- [CHANGELOG.md](CHANGELOG.md) - Version history
- [IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md) - **New security implementations**

**Backend:**
- [backend/README.md](backend/README.md) - **Backend proxy documentation**
- [backend/server.js](backend/server.js) - Express API server (OpenAI proxy)

---

## 🤝 Contributing

Contributions are welcome! Please read our contributing guidelines first.

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🌟 Roadmap

### v1.2 (Current - Pre-Release)
- ✅ AdMob integration
- ✅ Admin dashboard
- ✅ Onboarding flow
- ✅ GDPR compliance

### v1.3 (Q1 2025)
- 🔄 Real OpenAI integration
- 📸 OCR receipt scanning
- ☁️ Firestore cloud sync
- 📊 ML-based forecasting

### v1.4 (Q2 2025)
- ⌚ Watch app (Wear OS/watchOS)
- 🏠 Home screen widget
- 🌐 Web dashboard
- 👥 Family sharing

### v2.0 (Q3 2025)
- 🏦 Bank account integration
- 💳 Credit card tracking
- 📈 Advanced investment tracking
- 🎓 Financial education modules

---

## 📞 Support

- **Email:** support@cuzdanim.app
- **Website:** https://cuzdanim.app (coming soon)
- **Issues:** [GitHub Issues](https://github.com/yourusername/cuzdanim/issues)

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- OpenAI for AI capabilities
- Google AdMob for monetization
- Isar for fast local database
- fl_chart for beautiful charts
- All open-source contributors

---

## 📊 Stats

![GitHub stars](https://img.shields.io/github/stars/yourusername/cuzdanim?style=social)
![GitHub forks](https://img.shields.io/github/forks/yourusername/cuzdanim?style=social)
![GitHub watchers](https://img.shields.io/github/watchers/yourusername/cuzdanim?style=social)

---

**Made with ❤️ in Turkey**

*"Take control of your finances, one transaction at a time."*

---

**Version:** 1.2.0 (Pre-Release)  
**Last Updated:** November 8, 2024  
**Status:** Ready for final sprint 🚀
