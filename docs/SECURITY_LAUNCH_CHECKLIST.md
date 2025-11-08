# 🔐 Security Launch Checklist - Critical P0 Items

**App:** Cüzdanım v1.2.0  
**Target:** Production Release  
**Due Date:** Before App Store/Play Store Submission

---

## 🎯 Overview

**TR**: Bu liste, uygulamamızın güvenli bir şekilde yayınlanması için **MUTLAKA** tamamlanması gereken kritik güvenlik işlerini içerir. Her madde tersine mühendislik, API kötüye kullanımı veya veri ihlali risklerine karşı koruma sağlar.

**EN**: This list contains **MANDATORY** critical security tasks that must be completed before safely releasing our app. Each item protects against reverse engineering, API abuse, or data breach risks.

---

## 🔴 P0 - CRITICAL (Before Production)

### 1. ⚠️ API Key Security

#### ❌ Current Risk (Test Mode)
```dart
// ❌ TEHLIKE: Test API key APK'da gömülü
// lib/services/ai_service.dart
const OPENAI_API_KEY = 'sk-proj-test123...';  // Reverse engineering ile çıkarılabilir!
```

#### ✅ Required Action
**Implement Backend Proxy:**

```typescript
// backend/src/routes/ai.ts
import { OpenAI } from 'openai';

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY, // Server-side only
});

router.post('/ai/suggest', authenticateUser, rateLimiter, async (req, res) => {
  // 1. Verify user token
  const userId = req.user.id;
  
  // 2. Check quota (5 free/month, unlimited premium)
  const usage = await db.getMonthlyAiUsage(userId);
  const isPremium = await checkPremiumStatus(userId);
  
  if (!isPremium && usage >= 5) {
    return res.status(429).json({ 
      error: 'Aylık AI kullanım limitine ulaştınız. Premium\'a yükseltin.',
      upgradeUrl: '/premium'
    });
  }
  
  // 3. Call OpenAI (server-side, key never exposed)
  const completion = await openai.chat.completions.create({
    model: 'gpt-4-turbo',
    messages: [{ role: 'user', content: req.body.prompt }],
    max_tokens: 150,
  });
  
  // 4. Log usage
  await db.logAiUsage(userId, 1);
  
  res.json({ suggestion: completion.choices[0].message.content });
});
```

**Flutter Client Update:**
```dart
// lib/services/ai_service.dart
class AiService {
  static Future<String> getAiSuggestion(String prompt) async {
    final token = await _authService.getAccessToken();
    
    final response = await http.post(
      Uri.parse('https://api.cuzdanim.app/v1/ai/suggest'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'prompt': prompt}),
    );
    
    if (response.statusCode == 429) {
      throw QuotaExceededException();
    }
    
    if (response.statusCode == 401) {
      throw UnauthorizedException();
    }
    
    return jsonDecode(response.body)['suggestion'];
  }
}
```

**Checklist:**
- [ ] Backend `/ai/suggest` endpoint created
- [ ] OpenAI API key moved to backend env vars
- [ ] Flutter client updated to call backend API
- [ ] Rate limiting configured (5 req/min per user)
- [ ] Quota tracking implemented (5 free/month)
- [ ] Premium bypass tested (should fail without valid token)
- [ ] APK decompiled and verified (no API keys found)

**Verification:**
```bash
# Decompile APK and search for secrets
jadx -d /tmp/apk app-release.apk
grep -r "sk-proj\|openai\|api[_-]key" /tmp/apk/

# Expected: NO MATCHES
```

---

### 2. 🔒 AdMob Production IDs

#### ❌ Current Risk
```dart
// ❌ Using test IDs - will not generate revenue!
static const String _androidBannerId = 'ca-app-pub-3940256099942544/6300978111'; // TEST
```

#### ✅ Required Action
**Get Production IDs from AdMob Console:**

1. Go to https://apps.admob.google.com
2. Create app: "Cüzdanım" (com.example.cuzdanim)
3. Create ad units:
   - Banner Ad
   - Interstitial Ad
   - Rewarded Ad
4. Copy production IDs

**Update Configuration:**
```dart
// lib/services/ad_service.dart
class AdService {
  // ✅ Production IDs (from AdMob Console)
  static const String _androidBannerId = 'ca-app-pub-1234567890123456/9876543210';
  static const String _iosBannerId = 'ca-app-pub-1234567890123456/1234567890';
  
  static const String _androidInterstitialId = 'ca-app-pub-1234567890123456/1111111111';
  static const String _iosInterstitialId = 'ca-app-pub-1234567890123456/2222222222';
  
  static const String _androidRewardedId = 'ca-app-pub-1234567890123456/3333333333';
  static const String _iosRewardedId = 'ca-app-pub-1234567890123456/4444444444';
}
```

**Update AndroidManifest.xml:**
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-1234567890123456~9876543210"/>
```

**Update Info.plist (iOS):**
```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-1234567890123456~9876543210</string>
```

**Checklist:**
- [ ] AdMob account created
- [ ] App registered in AdMob Console
- [ ] Banner ad unit created
- [ ] Interstitial ad unit created
- [ ] Rewarded ad unit created
- [ ] Production IDs copied to `ad_service.dart`
- [ ] AndroidManifest.xml updated
- [ ] Info.plist updated (iOS)
- [ ] Test on real device (ads show correctly)
- [ ] Premium users don't see ads (verified)

**Security Note:**
- Ad IDs are NOT secrets (can be public)
- But configure **App restrictions** in Google Cloud Console:
  - Android package: com.example.cuzdanim
  - SHA-1: your_release_sha1_fingerprint

---

### 3. 🎨 App Icons & Screenshots

#### ❌ Current Risk
- Default Flutter icon = unprofessional, rejected by stores
- No screenshots = cannot publish

#### ✅ Required Action

**Icon Requirements:**
- **Android:** 512x512 PNG (adaptive icon: foreground + background)
- **iOS:** 1024x1024 PNG (no transparency)

**Generate Icons:**
```bash
# Install icon generator
flutter pub add flutter_launcher_icons --dev

# Configure pubspec.yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon/app_icon.png"
  adaptive_icon_foreground: "assets/icon/foreground.png"
  adaptive_icon_background: "#2196F3"

# Generate
flutter pub run flutter_launcher_icons
```

**Screenshot Requirements:**
- **Android:** 
  - Phone: 1080x1920 (minimum 2 screenshots)
  - Tablet (optional): 1600x2560
- **iOS:**
  - 6.5" display: 1242x2688
  - 5.5" display (optional): 1242x2208

**Recommended Screenshots:**
1. Dashboard with budget overview
2. Add transaction screen (voice input)
3. Reports with charts
4. AI Budget Coach suggestion
5. Goals tracking
6. Premium features comparison

**Checklist:**
- [ ] App icon designed (512x512 for Android, 1024x1024 for iOS)
- [ ] Icon generated with flutter_launcher_icons
- [ ] 6-8 screenshots captured (Turkish)
- [ ] 6-8 screenshots captured (English)
- [ ] Screenshots show NO personal data (use dummy data)
- [ ] Screenshots optimized (< 1MB each)

**Security Consideration:**
- Use **dummy financial data** in screenshots
- No real names, amounts, or categories
- Enable **demo mode** for screenshots:

```dart
// lib/config/app_config.dart
class AppConfig {
  static const bool isDemoMode = false; // Set to true for screenshots
  
  static List<Transaction> getDemoTransactions() {
    return [
      Transaction(amount: 150, type: TxType.expense, categoryId: 1, date: DateTime.now()),
      // More demo data...
    ];
  }
}
```

---

### 4. 🧪 Unit Tests (50%+ Coverage)

#### ❌ Current Risk
- No tests = bugs in production = security vulnerabilities

#### ✅ Required Action

**Critical Tests to Write:**

```dart
// test/services/ai_service_test.dart
test('AI service should use backend proxy', () async {
  final mockClient = MockClient((request) async {
    expect(request.url.toString(), contains('api.cuzdanim.app'));
    expect(request.headers['Authorization'], startsWith('Bearer '));
    return Response('{"suggestion": "test"}', 200);
  });
  
  final service = AiService(client: mockClient);
  final result = await service.getAiSuggestion('test');
  
  expect(result, 'test');
});

// test/services/ad_service_test.dart
test('Premium users should not see ads', () async {
  final appState = MockAppState(isPremium: true);
  final adWidget = AdBannerWidget(appState: appState);
  
  await tester.pumpWidget(MaterialApp(home: adWidget));
  
  expect(find.byType(AdWidget), findsNothing);
});

// test/data/isar_service_test.dart
test('Database should be encrypted', () async {
  final isarService = IsarService();
  final isar = await isarService.isar;
  
  expect(isar.isOpen, true);
  
  // Verify encryption key is not default
  final key = await FlutterSecureStorage().read(key: 'isar_key');
  expect(key, isNotNull);
  expect(key.length, greaterThan(32)); // Base64 of 32-byte key
});

// test/services/purchase_service_test.dart
test('Premium check should validate server-side', () async {
  final mockBackend = MockBackend(isPremium: false);
  final service = PurchaseService(backend: mockBackend);
  
  final isPremium = await service.isPremiumActive();
  
  expect(isPremium, false);
  expect(mockBackend.verifyCallCount, 1); // Called backend
});
```

**Run Tests:**
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

**Checklist:**
- [ ] AI service tests (backend proxy)
- [ ] Ad service tests (premium users)
- [ ] Encryption tests (Isar)
- [ ] Purchase service tests (server validation)
- [ ] Repository tests (CRUD operations)
- [ ] Coverage report generated
- [ ] Coverage ≥ 50% (target: 70%+)

---

### 5. 🏪 Store Descriptions

#### ❌ Current Risk
- No description = cannot publish

#### ✅ Required Action

**Turkish Description (Google Play - 4000 char max):**
```
💰 Cüzdanım - Akıllı Bütçe Yönetimi

Gelir ve giderlerinizi kolayca takip edin, bütçenizi yönetin, hedeflerinize ulaşın. Yapay zeka destekli bütçe koçunuz!

✨ ÖZELLİKLER

📊 Görsel Bütçe Yönetimi
• Kategori bazlı aylık bütçeler
• Renkli grafikler (Pasta, Çubuk, Çizgi)
• Ay bazlı trend analizi
• PDF/CSV dışa aktarma

🤖 AI Bütçe Koçu
• Akıllı harcama önerileri
• Anomali tespiti
• Hedef yol haritası
• Aylık/haftalık içgörüler

🎤 Sesli İşlem Ekleme
• Mikrofona bas, işlemi söyle
• Otomatik kategori tanıma
• Hızlı ve kolay

🔐 Güvenlik & Gizlilik
• Veriler cihazınızda şifreli
• Biyometrik kilit
• İnternet gerektirmez
• Hiçbir veri paylaşılmaz

🌍 Çoklu Dil & Para Birimi
• Türkçe & İngilizce
• TRY, USD, EUR, GBP desteği

💎 ÜCRETSİZ vs PREMİUM

Ücretsiz:
✅ Tüm temel özellikler
✅ 5 AI öneri/ay
⚠️ Reklam destekli

Premium (₺49.99/ay):
✨ Reklamsız deneyim
✨ Sınırsız AI önerileri
✨ Gelişmiş analitik
✨ PDF dışa aktarma
✨ Bulut yedekleme
🎁 7 gün ücretsiz deneme!

📈 NE YAPARSANIZ YAPIN, BÜTÇENİZİ TAKİP EDİN

"Mali özgürlük, mali disiplinle başlar." - Cüzdanım
```

**English Description:**
```
💰 Cüzdanım - Smart Budget Management

Track income & expenses, manage budget, reach goals. Your AI-powered budget coach!

✨ FEATURES

📊 Visual Budget Management
• Category-based monthly budgets
• Colorful charts (Pie, Bar, Line)
• Month-over-month trend analysis
• PDF/CSV export

🤖 AI Budget Coach
• Smart spending suggestions
• Anomaly detection
• Goal roadmap
• Monthly/weekly insights

🎤 Voice Transaction Entry
• Tap mic, speak transaction
• Auto category recognition
• Fast & easy

🔐 Security & Privacy
• Encrypted local storage
• Biometric lock
• Works offline
• No data sharing

🌍 Multi-language & Currency
• Turkish & English
• TRY, USD, EUR, GBP support

💎 FREE vs PREMIUM

Free:
✅ All core features
✅ 5 AI suggestions/month
⚠️ Ad-supported

Premium (₺49.99/month):
✨ Ad-free experience
✨ Unlimited AI
✨ Advanced analytics
✨ PDF export
✨ Cloud backup
🎁 7-day free trial!

📈 WHATEVER YOU DO, TRACK YOUR BUDGET

"Financial freedom starts with financial discipline." - Cüzdanım
```

**Checklist:**
- [ ] Turkish description written (< 4000 chars)
- [ ] English description written (< 4000 chars)
- [ ] Keywords included (bütçe, finans, gelir, gider, AI)
- [ ] Premium features highlighted
- [ ] Free trial mentioned
- [ ] Emoji used for visual appeal
- [ ] No misleading claims
- [ ] Privacy emphasized

---

### 6. ⚡ Performance Profiling

#### ❌ Current Risk
- Slow app = bad reviews = security overlooked

#### ✅ Required Action

**Profile App:**
```bash
# Run in profile mode
flutter run --profile

# Open DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

**Key Metrics to Check:**
- **Frame render time:** < 16ms (60 FPS)
- **App startup:** < 3 seconds
- **Database queries:** < 100ms
- **Memory usage:** < 100MB
- **Build size:** < 25MB

**Optimize Charts:**
```dart
// lib/ui/screens/reports_screen.dart
// Downsample large datasets
List<FlSpot> _downsampleData(List<FlSpot> data, int maxPoints) {
  if (data.length <= maxPoints) return data;
  
  final step = data.length / maxPoints;
  return List.generate(maxPoints, (i) => data[(i * step).floor()]);
}

// Use in charts
final chartData = _downsampleData(allTransactions, 30); // Max 30 points
```

**Checklist:**
- [ ] Profile mode tested
- [ ] Frame render time < 16ms
- [ ] Startup time < 3 seconds
- [ ] Chart rendering optimized
- [ ] Image assets optimized
- [ ] Unnecessary rebuilds eliminated
- [ ] Memory leaks checked

---

### 7. 🔗 RevenueCat Integration

#### ❌ Current Risk
- Manual receipt validation = bypassable
- No subscription management

#### ✅ Required Action

**Setup RevenueCat:**
1. Go to https://app.revenuecat.com
2. Create project: "Cüzdanım"
3. Add Android app (package: com.example.cuzdanim)
4. Add iOS app (bundle: com.example.cuzdanim)
5. Configure products:
   - Monthly: `premium_monthly` (₺49.99)
   - Yearly: `premium_yearly` (₺399.99)
6. Copy public API key

**Integrate:**
```dart
// lib/services/purchase_service.dart
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseService {
  static Future<void> initialize() async {
    await Purchases.setLogLevel(LogLevel.debug);
    
    PurchasesConfiguration configuration = PurchasesConfiguration(
      'YOUR_REVENUECAT_PUBLIC_KEY',
    );
    await Purchases.configure(configuration);
  }
  
  static Future<bool> isPremiumActive() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all['premium']?.isActive == true;
    } catch (e) {
      print('Error checking premium: $e');
      return false; // Fail closed
    }
  }
  
  static Future<void> purchasePremium({bool isYearly = false}) async {
    try {
      final offerings = await Purchases.getOfferings();
      final package = isYearly 
          ? offerings.current?.annual 
          : offerings.current?.monthly;
      
      if (package != null) {
        final customerInfo = await Purchases.purchasePackage(package);
        print('Purchase successful: ${customerInfo.entitlements.all}');
      }
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        print('User cancelled purchase');
      } else {
        print('Error purchasing: $e');
      }
    }
  }
}
```

**Webhook Setup (Backend):**
```javascript
// backend/src/webhooks/revenuecat.ts
app.post('/webhooks/revenuecat', async (req, res) => {
  const event = req.body;
  
  // Verify webhook signature
  const signature = req.headers['x-revenuecat-signature'];
  if (!verifySignature(req.body, signature)) {
    return res.status(401).send('Invalid signature');
  }
  
  // Handle events
  switch (event.type) {
    case 'INITIAL_PURCHASE':
    case 'RENEWAL':
      await db.users.update(
        { rcUserId: event.app_user_id },
        { isPremium: true, premiumUntil: event.expiration_at_ms }
      );
      break;
      
    case 'CANCELLATION':
    case 'EXPIRATION':
      await db.users.update(
        { rcUserId: event.app_user_id },
        { isPremium: false }
      );
      break;
  }
  
  res.status(200).send('OK');
});
```

**Checklist:**
- [ ] RevenueCat account created
- [ ] App configured (Android + iOS)
- [ ] Products created (monthly + yearly)
- [ ] Public API key added to Flutter app
- [ ] `initialize()` called in main()
- [ ] `isPremiumActive()` used for feature gating
- [ ] Webhook endpoint created
- [ ] Webhook URL configured in RevenueCat
- [ ] Test purchase completed (sandbox mode)
- [ ] Restore purchases tested

---

## 📊 Progress Tracker

**Total P0 Items:** 7  
**Completed:** ☐☐☐☐☐☐☐ (0/7)

| Item | Status | Owner | Due Date |
|------|--------|-------|----------|
| 1. API Key Security | ⏳ Pending | Backend Dev | Nov 15 |
| 2. AdMob Production IDs | ⏳ Pending | Mobile Dev | Nov 12 |
| 3. App Icons & Screenshots | ⏳ Pending | Designer | Nov 18 |
| 4. Unit Tests (50%+) | ⏳ Pending | QA + Dev | Nov 20 |
| 5. Store Descriptions | ⏳ Pending | Marketing | Nov 18 |
| 6. Performance Profiling | ⏳ Pending | Mobile Dev | Nov 22 |
| 7. RevenueCat Integration | ⏳ Pending | Backend + Mobile | Nov 25 |

**Status Legend:**
- ⏳ Pending
- 🔄 In Progress
- ✅ Complete
- ❌ Blocked

---

## 🚨 Risk Assessment

| Item | Security Risk if Skipped | Business Risk |
|------|--------------------------|---------------|
| API Key Security | 🔴 **CRITICAL** - Unlimited OpenAI charges | $$$$ potential loss |
| AdMob IDs | 🟡 Low - No revenue but app works | No ad revenue |
| Icons/Screenshots | 🟢 None | Cannot publish |
| Unit Tests | 🟠 Medium - Bugs in production | Security vulnerabilities |
| Store Descriptions | 🟢 None | Cannot publish |
| Performance | 🟡 Low - Slow app, bad UX | Bad reviews |
| RevenueCat | 🟠 Medium - Premium bypassable | Revenue loss |

**Decision Matrix:**
- 🔴 **CRITICAL**: MUST complete before launch
- 🟠 **MEDIUM**: Should complete, document if skipped
- 🟡 **LOW**: Nice to have, can defer
- 🟢 **NONE**: No security impact

---

## ✅ Final Approval

**All P0 items completed:** ☐ YES ☐ NO

**Approved for Production:** ☐ YES ☐ NO

**Approver:**
- Name: _________________________
- Role: Security Lead / CTO
- Date: _________________________
- Signature: _________________________

---

**Document Version:** 1.0  
**Created:** November 8, 2024  
**Owner:** Security & Development Teams

**Status:** ⏳ **IN PROGRESS**

*"Security is not optional. It's the foundation of trust."*

