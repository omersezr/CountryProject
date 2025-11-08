# 🔐 Cüzdanım – Security Hardening Guide

**Version:** 1.2.0  
**Date:** November 8, 2024  
**Scope:** APK/AAB protection, secrets handling, network security, backend auth, premium/ads integrity, data protection, logging, legal & store compliance.

**References:** OWASP MASVS, OWASP MASTG (Mobile Application Security Testing Guide)

---

## 🎯 Executive Summary / Yönetici Özeti

**TR**: Bu rehber, Cüzdanım uygulamasının production ortamında saldırılara karşı korunması için gerekli tüm güvenlik önlemlerini içerir. **API key'lerin APK'dan çıkarılmasını engellemek, premium bypass saldırılarını önlemek, MITM saldırılarından korunmak** ve kullanıcı verilerini şifrelemek temel hedeflerimizdir.

**EN**: This guide covers all security measures required to protect the Cüzdanım app in production against attacks. Our primary goals are to **prevent API key extraction from APK, prevent premium bypass attacks, protect against MITM attacks**, and encrypt user data.

---

## 1️⃣ 🔑 API Keys & Secrets Management (Sırlar Yönetimi)

### ❌ ASLA YAPMAYIN / NEVER DO THIS

```dart
// ❌ TEHLIKE: APK'da şifresiz API key
const OPENAI_API_KEY = 'sk-proj-abc123...';  // REVERSE-ENGINEERING ile çıkarılır!

// ❌ TEHLIKE: .env dosyası bile yeterli değil (APK'ya gömülür)
final key = dotenv.env['OPENAI_API_KEY'];  // jadx ile görülür!
```

### ✅ DOĞRU YÖNTEİM / CORRECT METHOD

**Architecture: App → Your Backend → Third-Party API**

```
┌─────────┐          ┌─────────────┐          ┌──────────────┐
│  App    │ ─Token→  │ Your Server │ ─APIKey→ │ OpenAI/AdMob │
│ (Public)│          │  (Private)  │          │  (3rd Party) │
└─────────┘          └─────────────┘          └──────────────┘
```

**Backend Endpoint Example:**
```javascript
// Node.js/Express backend
app.post('/api/ai/suggest', authenticateUser, rateLimiter, async (req, res) => {
  // 1. Verify user JWT
  const userId = req.user.id;
  
  // 2. Check quota (5 free, unlimited premium)
  const usage = await db.getMonthlyUsage(userId);
  const isPremium = await db.isPremiumUser(userId);
  
  if (!isPremium && usage >= 5) {
    return res.status(429).json({ error: 'Quota exceeded. Upgrade to Premium.' });
  }
  
  // 3. Call OpenAI with YOUR key (server-side only)
  const response = await openai.chat.completions.create({
    model: 'gpt-4',
    messages: req.body.messages,
    max_tokens: 150,
  });
  
  // 4. Log usage
  await db.logAiUsage(userId, req.body.messages.length);
  
  res.json({ suggestion: response.choices[0].message.content });
});
```

**Flutter Client:**
```dart
// lib/services/ai_service.dart
Future<String> getAiSuggestion(String prompt) async {
  final token = await _authService.getAccessToken(); // Short-lived JWT
  
  final response = await http.post(
    Uri.parse('https://api.cuzdanim.app/v1/ai/suggest'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'prompt': prompt}),
  );
  
  if (response.statusCode == 429) {
    throw QuotaExceededException('Aylık AI kullanım limitine ulaştınız');
  }
  
  return jsonDecode(response.body)['suggestion'];
}
```

### 🔐 Backend Security Measures

**Rate Limiting:**
```javascript
const rateLimit = require('express-rate-limit');

const aiLimiter = rateLimit({
  windowMs: 60 * 1000, // 1 minute
  max: 5, // 5 requests per minute per user
  keyGenerator: (req) => req.user.id,
  handler: (req, res) => {
    res.status(429).json({ error: 'Too many requests. Try again later.' });
  },
});

app.use('/api/ai/', aiLimiter);
```

**IP Whitelisting (Optional):**
```javascript
const ipWhitelist = ['YOUR_APP_SERVERS', 'YOUR_CLOUD_IPs'];

app.use((req, res, next) => {
  const clientIp = req.ip;
  if (!ipWhitelist.includes(clientIp)) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  next();
});
```

**Audit Logging:**
```javascript
await db.auditLog.insert({
  userId: req.user.id,
  action: 'ai_suggest',
  endpoint: '/api/ai/suggest',
  ip: req.ip,
  userAgent: req.headers['user-agent'],
  timestamp: new Date(),
  success: true,
});
```

### 🔄 Key Rotation Runbook

**Quarterly Rotation Schedule:**
```bash
# 1. Generate new API key from OpenAI
NEW_KEY=sk-proj-NEW123...

# 2. Update server environment
export OPENAI_API_KEY_ACTIVE=$NEW_KEY
export OPENAI_API_KEY_BACKUP=$OLD_KEY  # Fallback for 7 days

# 3. Monitor error rates (should be 0%)

# 4. After 7 days, remove backup key
unset OPENAI_API_KEY_BACKUP

# 5. Revoke old key from OpenAI dashboard
```

---

## 2️⃣ 🧱 APK/AAB Protection (İkili Koruma)

### ProGuard/R8 Configuration

**android/app/build.gradle:**
```gradle
android {
    buildTypes {
        release {
            // Obfuscation & optimization
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
            
            // Remove debug info
            debuggable false
            jniDebuggable false
            renderscriptDebuggable false
            
            // Strip native debug symbols
            ndk {
                debugSymbolLevel 'NONE'
            }
        }
    }
}
```

**android/app/proguard-rules.pro:**
```proguard
# Keep Flutter classes
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Keep Isar models (required for reflection)
-keep class com.example.cuzdanim.models.** { *; }

# Obfuscate everything else
-repackageclasses
-allowaccessmodification

# Remove logging
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}

# Strip sensitive strings (basic obfuscation)
-adaptclassstrings
```

### Code Obfuscation Best Practices

**Obfuscate Critical Strings:**
```dart
// lib/config/obfuscated_config.dart
class ObfuscatedConfig {
  // XOR obfuscation (basic, but slows reverse engineering)
  static String _decode(List<int> encoded, int key) {
    return String.fromCharCodes(encoded.map((b) => b ^ key));
  }
  
  // Backend API URL (obfuscated)
  static String get apiBaseUrl => _decode([
    104, 116, 116, 112, 115, 58, 47, 47, 97, 112, 105, 46, 99, 117, 122, 100, 97, 110, 105, 109, 46, 97, 112, 112
  ], 0); // 'https://api.cuzdanim.app'
  
  // Premium check endpoint
  static String get premiumCheckPath => _decode([47, 118, 49, 47, 112, 114, 101, 109, 105, 117, 109], 0); // '/v1/premium'
}
```

**Note:** This is **NOT** a security solution, but adds friction for attackers.

### Verification with jadx

```bash
# Decompile APK with jadx
jadx -d output/ app-release.apk

# Check if secrets are visible
grep -r "sk-proj" output/  # Should return NOTHING
grep -r "OPENAI" output/   # Should be obfuscated or absent
grep -r "apiKey" output/   # Check for any key references

# Check obfuscation quality
ls output/sources/  # Should see a/b/c.java instead of readable names
```

---

## 3️⃣ 🌐 Network Security (Ağ Güvenliği)

### Enforce HTTPS Only

**AndroidManifest.xml:**
```xml
<application
    android:usesCleartextTraffic="false"
    android:networkSecurityConfig="@xml/network_security_config">
```

**android/app/src/main/res/xml/network_security_config.xml:**
```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <!-- Disable cleartext traffic globally -->
    <base-config cleartextTrafficPermitted="false">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>
    
    <!-- Exception for localhost (debug only, remove in production!) -->
    <domain-config cleartextTrafficPermitted="false">
        <domain includeSubdomains="true">api.cuzdanim.app</domain>
        <!-- No cleartext allowed -->
    </domain-config>
</network-security-config>
```

### SSL Pinning (Certificate/Public Key)

**pubspec.yaml:**
```yaml
dependencies:
  http_certificate_pinning: ^2.1.1
```

**lib/services/pinned_http_client.dart:**
```dart
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

class PinnedHttpClient {
  static final List<String> _pinnedCertificates = [
    // SHA-256 of your server's public key (backup + active)
    'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=', // Active cert
    'sha256/BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=', // Backup cert (for rotation)
  ];
  
  static Future<http.Response> post(String url, Map<String, String> headers, String body) async {
    try {
      final response = await HttpCertificatePinning.check(
        serverURL: url,
        headerHttp: headers,
        sha: _pinnedCertificates,
        timeout: 30,
        type: SHA.SHA256,
      );
      
      return http.Response(response.body, response.statusCode);
    } catch (e) {
      // Pinning failed - possible MITM attack!
      print('⚠️ SSL Pinning failed: $e');
      throw SecurityException('Connection not secure');
    }
  }
}
```

**Usage:**
```dart
// Instead of http.post(), use PinnedHttpClient.post()
final response = await PinnedHttpClient.post(
  'https://api.cuzdanim.app/v1/ai/suggest',
  {'Authorization': 'Bearer $token'},
  jsonEncode(body),
);
```

**How to Get Your Certificate SHA-256:**
```bash
# Method 1: OpenSSL
openssl s_client -connect api.cuzdanim.app:443 < /dev/null | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64

# Method 2: Chrome DevTools
# Open https://api.cuzdanim.app > DevTools > Security > View Certificate > Details > Copy SHA-256 fingerprint
```

### Certificate Rotation Strategy

```
Week 0: Server has Cert A (active)
Week 1: Generate Cert B, configure server with both A & B
Week 2: Ship app update with pins for A & B
Week 4: Remove Cert A from server
Week 5: Ship app update with only B pinned
Week 8: Generate Cert C, repeat cycle
```

### Anti-Replay Protection

**Backend:**
```javascript
const recentNonces = new Set(); // Use Redis in production

app.post('/api/ai/suggest', async (req, res) => {
  const { nonce, timestamp, signature } = req.headers;
  
  // 1. Check timestamp (±5 minutes)
  const now = Date.now();
  if (Math.abs(now - timestamp) > 5 * 60 * 1000) {
    return res.status(401).json({ error: 'Request expired' });
  }
  
  // 2. Check nonce uniqueness
  if (recentNonces.has(nonce)) {
    return res.status(401).json({ error: 'Replay attack detected' });
  }
  recentNonces.add(nonce);
  setTimeout(() => recentNonces.delete(nonce), 10 * 60 * 1000); // Expire after 10 min
  
  // 3. Verify signature (HMAC with user secret)
  const expectedSignature = crypto
    .createHmac('sha256', userSecret)
    .update(`${nonce}${timestamp}${JSON.stringify(req.body)}`)
    .digest('hex');
    
  if (signature !== expectedSignature) {
    return res.status(401).json({ error: 'Invalid signature' });
  }
  
  // Process request...
});
```

**Flutter Client:**
```dart
Future<String> _generateSignedRequest(Map<String, dynamic> body) async {
  final nonce = Uuid().v4();
  final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
  final userSecret = await _secureStorage.read(key: 'user_secret'); // From login
  
  final message = '$nonce$timestamp${jsonEncode(body)}';
  final signature = Hmac(sha256, utf8.encode(userSecret))
      .convert(utf8.encode(message))
      .toString();
  
  return jsonEncode({
    'nonce': nonce,
    'timestamp': timestamp,
    'signature': signature,
    'body': body,
  });
}
```

**OWASP MASVS**: MASVS-NETWORK-1, MASVS-NETWORK-2

---

## 4️⃣ 📱 Device & Integrity Checks (Cihaz Bütünlüğü)

### Play Integrity API

**pubspec.yaml:**
```yaml
dependencies:
  play_integrity: ^2.0.0
```

**lib/services/integrity_service.dart:**
```dart
import 'package:play_integrity/play_integrity.dart';

class IntegrityService {
  static Future<String?> getIntegrityToken() async {
    try {
      final token = await PlayIntegrity.requestIntegrityToken(
        nonce: _generateNonce(), // Random nonce per request
      );
      return token;
    } catch (e) {
      print('Integrity check failed: $e');
      return null;
    }
  }
  
  static String _generateNonce() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }
}
```

**Backend Verification:**
```javascript
const { google } = require('googleapis');

async function verifyIntegrityToken(token) {
  const response = await google.playintegrity('v1').decodeIntegrityToken({
    packageName: 'com.example.cuzdanim',
    body: { integrityToken: token },
  });
  
  const { appIntegrity, deviceIntegrity, accountDetails } = response.data.tokenPayloadExternal;
  
  // Check app integrity
  if (appIntegrity.appRecognitionVerdict !== 'PLAY_RECOGNIZED') {
    throw new Error('App not recognized by Play Store');
  }
  
  // Check device integrity
  if (!deviceIntegrity.deviceRecognitionVerdict.includes('MEETS_DEVICE_INTEGRITY')) {
    throw new Error('Device integrity compromised');
  }
  
  // Check licensing (optional)
  if (accountDetails.appLicensingVerdict !== 'LICENSED') {
    throw new Error('App not licensed');
  }
  
  return true;
}

// Use in protected endpoints
app.post('/api/premium/unlock', async (req, res) => {
  const integrityToken = req.headers['x-integrity-token'];
  
  try {
    await verifyIntegrityToken(integrityToken);
    // Proceed with premium unlock...
  } catch (err) {
    return res.status(403).json({ error: 'Integrity check failed' });
  }
});
```

### Root/Jailbreak Detection

**pubspec.yaml:**
```yaml
dependencies:
  flutter_jailbreak_detection: ^1.10.0
```

**lib/services/security_service.dart:**
```dart
import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';

class SecurityService {
  static Future<bool> isDeviceSecure() async {
    final isJailbroken = await FlutterJailbreakDetection.jailbroken;
    final isDeveloperMode = await FlutterJailbreakDetection.developerMode;
    
    return !isJailbroken && !isDeveloperMode;
  }
  
  static Future<void> checkDeviceSecurityOnLaunch() async {
    final isSecure = await isDeviceSecure();
    
    if (!isSecure) {
      // Soft warning (don't block entirely, but degrade features)
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('⚠️ Güvenlik Uyarısı'),
          content: Text(
            'Cihazınız root/jailbreak edilmiş görünüyor. '
            'Güvenlik nedeniyle bazı özellikler kısıtlanmıştır.'
          ),
          actions: [
            TextButton(
              onPressed: () => exit(0),
              child: Text('Çık'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Risk Alarak Devam Et'),
            ),
          ],
        ),
      );
      
      // Degrade features (disable cloud backup, biometric, etc.)
      await appState.setRootedDevice(true);
    }
  }
}
```

**OWASP MASVS**: MASVS-RESILIENCE-1, MASVS-RESILIENCE-2

---

## 5️⃣ 💎 Premium & Subscription Security

### Never Trust Client-Only Checks

**❌ WRONG (Bypassable):**
```dart
// Client-side check only - easily bypassed!
if (appState.settings.value?.isPremium == true) {
  // Grant premium feature
}
```

### ✅ Correct: Server-Side Validation

**RevenueCat Integration:**
```dart
// lib/services/purchase_service.dart
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseService {
  static Future<void> initRevenueCat() async {
    await Purchases.configure(PurchasesConfiguration(
      'YOUR_REVENUECAT_API_KEY',
    ));
  }
  
  static Future<bool> isPremiumActive() async {
    try {
      final purchaserInfo = await Purchases.getCustomerInfo();
      final entitlements = purchaserInfo.entitlements.all;
      
      // Check server-validated entitlement
      return entitlements['premium']?.isActive == true;
    } catch (e) {
      print('Failed to check premium status: $e');
      return false; // Fail closed
    }
  }
  
  static Future<void> purchasePremium() async {
    try {
      final offerings = await Purchases.getOfferings();
      final package = offerings.current?.monthly;
      
      if (package != null) {
        await Purchases.purchasePackage(package);
        // RevenueCat validates receipt server-side
      }
    } catch (e) {
      throw PurchaseException('Purchase failed: $e');
    }
  }
}
```

**Backend: Issue Short-Lived Tokens**
```javascript
// After RevenueCat webhook confirms purchase
app.post('/webhook/revenuecat', async (req, res) => {
  const { event, subscriber } = req.body;
  
  if (event.type === 'INITIAL_PURCHASE' || event.type === 'RENEWAL') {
    // Issue short-lived premium token (15 min expiry)
    const premiumToken = jwt.sign(
      { userId: subscriber.original_app_user_id, premium: true },
      JWT_SECRET,
      { expiresIn: '15m' }
    );
    
    // Store in DB with expiry
    await db.premiumTokens.insert({
      userId: subscriber.original_app_user_id,
      token: premiumToken,
      expiresAt: new Date(Date.now() + 15 * 60 * 1000),
    });
  }
  
  res.status(200).send('OK');
});

// Premium endpoint checks token
app.post('/api/premium/export-pdf', authenticateUser, async (req, res) => {
  const premiumToken = req.headers['x-premium-token'];
  
  try {
    const decoded = jwt.verify(premiumToken, JWT_SECRET);
    if (!decoded.premium) throw new Error('Not premium');
    
    // Proceed with PDF generation...
  } catch (err) {
    return res.status(403).json({ error: 'Premium subscription required' });
  }
});
```

**Flutter: Present Token Per Request**
```dart
Future<void> exportPdfPremium() async {
  // Get fresh premium token from local cache or backend
  final premiumToken = await _getPremiumToken();
  
  final response = await http.post(
    Uri.parse('https://api.cuzdanim.app/v1/premium/export-pdf'),
    headers: {
      'Authorization': 'Bearer ${await _authService.getAccessToken()}',
      'X-Premium-Token': premiumToken,
    },
  );
  
  if (response.statusCode == 403) {
    // Token expired or invalid - refresh
    await PurchaseService.refreshPremiumStatus();
    throw PremiumExpiredException();
  }
}
```

**OWASP MASVS**: MASVS-AUTH-1, MASVS-RESILIENCE-3

---

## 6️⃣ 🗄️ Local Data Security (Yerel Veri Güvenliği)

### Encrypted Isar Database

**lib/data/isar_service.dart:**
```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class IsarService {
  static const _secureStorage = FlutterSecureStorage();
  late Isar _isar;
  
  Future<Isar> get isar async {
    if (_isar.isOpen) return _isar;
    
    // Get encryption key from Keystore/Keychain
    String? encryptionKey = await _secureStorage.read(key: 'isar_key');
    
    if (encryptionKey == null) {
      // Generate new 256-bit key
      final random = Random.secure();
      final bytes = List<int>.generate(32, (_) => random.nextInt(256));
      encryptionKey = base64Url.encode(bytes);
      await _secureStorage.write(key: 'isar_key', value: encryptionKey);
    }
    
    final dir = await getApplicationDocumentsDirectory();
    
    _isar = await Isar.open(
      [TransactionSchema, CategorySchema, GoalSchema, AppSettingsSchema],
      directory: dir.path,
      encryptionKey: encryptionKey, // ← Encryption enabled
    );
    
    return _isar;
  }
}
```

**Key Rotation (Advanced):**
```dart
Future<void> rotateEncryptionKey() async {
  // 1. Read all data with old key
  final oldIsar = await isar; // Uses current key
  final allTransactions = await oldIsar.transactions.where().findAll();
  // ... read all other collections
  
  // 2. Generate new key
  final random = Random.secure();
  final newKeyBytes = List<int>.generate(32, (_) => random.nextInt(256));
  final newKey = base64Url.encode(newKeyBytes);
  
  // 3. Close old database
  await oldIsar.close();
  
  // 4. Delete old database file
  final dir = await getApplicationDocumentsDirectory();
  final dbFile = File('${dir.path}/default.isar');
  await dbFile.delete();
  
  // 5. Save new key
  await _secureStorage.write(key: 'isar_key', value: newKey);
  
  // 6. Open new database with new key
  final newIsar = await Isar.open(
    [TransactionSchema, CategorySchema, GoalSchema, AppSettingsSchema],
    directory: dir.path,
    encryptionKey: newKey,
  );
  
  // 7. Re-insert all data
  await newIsar.writeTxn(() async {
    await newIsar.transactions.putAll(allTransactions);
    // ... insert all other collections
  });
}
```

### Prevent Screenshots on Sensitive Screens

**lib/ui/screens/add_transaction_screen.dart:**
```dart
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

class AddTransactionScreen extends StatefulWidget {
  @override
  void initState() {
    super.initState();
    _enableScreenshotProtection();
  }
  
  Future<void> _enableScreenshotProtection() async {
    if (Platform.isAndroid) {
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    }
  }
  
  @override
  void dispose() {
    _disableScreenshotProtection();
    super.dispose();
  }
  
  Future<void> _disableScreenshotProtection() async {
    if (Platform.isAndroid) {
      await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
    }
  }
}
```

### Android Backup Configuration

**AndroidManifest.xml:**
```xml
<application
    android:allowBackup="false"
    android:fullBackupContent="false">
    <!-- Disable auto-backup to prevent data leaks -->
</application>
```

**OWASP MASVS**: MASVS-STORAGE-1, MASVS-STORAGE-2

---

## 7️⃣ 🔧 Project & Keys Configuration

### Google Play App Signing (Recommended)

**Setup:**
1. Go to Google Play Console > Setup > App Signing
2. Enroll in Play App Signing
3. Upload your upload key (NOT your app signing key)
4. Google manages the app signing key securely

**Benefits:**
- Google holds the ultimate signing key (secure vault)
- You can rotate upload keys without app update
- Key loss recovery possible

### Environment Separation

```
Development:
- Package: com.example.cuzdanim.dev
- Firebase: cuzdanim-dev
- SHA-1: <dev_sha>
- Backend: https://dev-api.cuzdanim.app

Staging:
- Package: com.example.cuzdanim.staging
- Firebase: cuzdanim-staging
- SHA-1: <staging_sha>
- Backend: https://staging-api.cuzdanim.app

Production:
- Package: com.example.cuzdanim
- Firebase: cuzdanim-prod
- SHA-1: <prod_sha>
- Backend: https://api.cuzdanim.app
```

**android/app/build.gradle:**
```gradle
android {
    flavorDimensions "environment"
    productFlavors {
        dev {
            dimension "environment"
            applicationIdSuffix ".dev"
            versionNameSuffix "-dev"
            resValue "string", "app_name", "Cüzdanım Dev"
        }
        staging {
            dimension "environment"
            applicationIdSuffix ".staging"
            versionNameSuffix "-staging"
            resValue "string", "app_name", "Cüzdanım Staging"
        }
        prod {
            dimension "environment"
            resValue "string", "app_name", "Cüzdanım"
        }
    }
}
```

### Google Cloud API Key Restrictions

**Google Cloud Console > Credentials:**
```
API Key: Android AdMob Key
- Application restrictions: Android apps
  - Package name: com.example.cuzdanim
  - SHA-1: <your_prod_sha1>
- API restrictions: 
  - AdMob API
  - (No other APIs)
```

**OWASP MASVS**: MASVS-PLATFORM-2

---

## 8️⃣ 📣 Ads & Analytics Privacy

### Always Use Latest SDKs

```yaml
dependencies:
  google_mobile_ads: ^5.0.0  # Check for updates monthly
```

**Monitor Security Bulletins:**
- https://developers.google.com/admob/android/rel-notes
- https://groups.google.com/g/google-admob-ads-sdk

### GDPR Consent Management

**lib/ui/widgets/consent_dialog.dart:**
```dart
// Already implemented - ensure it's called on first launch
Future<void> showConsentDialogIfNeeded() async {
  final hasConsented = await _secureStorage.read(key: 'gdpr_consent');
  
  if (hasConsented == null) {
    final consent = await showDialog<ConsentResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ConsentDialog(),
    );
    
    if (consent != null) {
      // Configure AdMob based on consent
      final consentInfo = ConsentInformation.instance;
      if (consent.personalizedAds) {
        await consentInfo.reset(); // Allow personalized ads
      } else {
        // Request non-personalized ads only
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(testDeviceIds: [], maxAdContentRating: MaxAdContentRating.g),
        );
      }
      
      await _secureStorage.write(
        key: 'gdpr_consent',
        value: jsonEncode(consent.toJson()),
      );
    }
  }
}
```

### Admin Analytics Access Control

**lib/ui/screens/admin/admin_dashboard_screen.dart:**
```dart
@override
Widget build(BuildContext context) {
  final appState = Provider.of<AppState>(context);
  final userEmail = appState.userEmail; // From Firebase Auth
  
  // Check admin access
  if (!AdminConfig.isAdmin(userEmail)) {
    return Scaffold(
      appBar: AppBar(title: Text('Access Denied')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('This screen is only accessible to administrators.'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
  
  // Admin dashboard content...
  return Scaffold(...);
}
```

**No "Secret Dev Mode":**
- All admin features must require explicit authentication
- No hidden gestures (e.g., "tap 10 times") without password
- Log all admin actions for audit trail

**OWASP MASVS**: MASVS-STORAGE-1 (privacy), MASVS-AUTH-1 (admin access)

---

## 9️⃣ 🧾 Logging & Crash Reporting

### Sanitize Sensitive Data

**❌ WRONG:**
```dart
print('User API key: $apiKey');  // Leaks to logcat!
Crashlytics.log('Transaction: ${transaction.toJson()}');  // May contain PII
```

**✅ CORRECT:**
```dart
// lib/utils/logger.dart
class SecureLogger {
  static void log(String message, {Map<String, dynamic>? metadata}) {
    if (kDebugMode) {
      print('[DEBUG] $message');
    }
    
    // Production: Send to Crashlytics with PII scrubbed
    if (!kDebugMode) {
      final sanitized = _sanitizeMetadata(metadata);
      FirebaseCrashlytics.instance.log('$message | $sanitized');
    }
  }
  
  static Map<String, dynamic> _sanitizeMetadata(Map<String, dynamic>? data) {
    if (data == null) return {};
    
    final sanitized = Map<String, dynamic>.from(data);
    
    // Remove sensitive fields
    sanitized.remove('password');
    sanitized.remove('token');
    sanitized.remove('apiKey');
    sanitized.remove('email'); // Mask email
    
    // Mask financial amounts (keep only last 2 digits)
    if (sanitized.containsKey('amount')) {
      final amount = sanitized['amount'];
      sanitized['amount'] = '***${amount.toString().substring(amount.toString().length - 2)}';
    }
    
    return sanitized;
  }
  
  static void recordError(dynamic error, StackTrace stack, {bool fatal = false}) {
    if (kDebugMode) {
      print('[ERROR] $error\n$stack');
      return;
    }
    
    FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: fatal,
      information: ['Sanitized error report'],
    );
  }
}
```

### Production Logging Configuration

**lib/main.dart:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kReleaseMode) {
    // Disable debug prints in production
    debugPrint = (String? message, {int? wrapWidth}) {};
    
    // Initialize Crashlytics
    await Firebase.initializeApp();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    
    // Catch async errors
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
  
  runApp(MyApp());
}
```

### Crashlytics Data Retention

**Firebase Console > Crashlytics > Settings:**
- Data retention: 90 days (minimum required)
- Automatic data deletion: Enabled
- User ID collection: Disabled (or hashed)

**OWASP MASVS**: MASVS-STORAGE-1, MASVS-PRIVACY-1

---

## 🔟 ⚖️ Legal & Store Compliance

### Privacy Policy Requirements

**docs/PRIVACY_POLICY.md** (Already created, verify these sections):

✅ **Data Collection:**
- Financial data: Stored locally, encrypted, never transmitted
- API keys: Not stored in app, server-side only
- Analytics: Anonymous, opt-in
- Ads: Ad ID, impressions (Free tier only)

✅ **Third-Party Services:**
- Google AdMob: Ad serving (Free tier)
- OpenAI: AI suggestions (anonymized, via backend)
- Firebase: Optional cloud backup (opt-in)

✅ **User Rights (GDPR/KVKK):**
- Right to access data
- Right to delete data
- Right to export data (CSV/PDF)
- Right to opt-out of ads (Premium upgrade)

✅ **Data Retention:**
- Local: Until app deletion
- Cloud backup: Until manual deletion
- Crashlytics: 90 days
- Backend logs: 30 days

### App Store Data Safety Declaration

**Google Play Console > App Content > Data Safety:**

```
Does your app collect or share any of the required user data types?
☑️ YES

Data types collected:
☑️ Financial info (User-provided, stored locally)
  - Transaction history
  - Budget data
  - Financial goals
  - NOT shared with third parties

☐ Personal info
  - Only email (for Firebase Auth, optional)
  
☑️ App activity
  - Ad impressions (Free tier only)
  - Anonymous usage analytics
  
Security practices:
☑️ Data is encrypted in transit (HTTPS)
☑️ Data is encrypted at rest (Isar encryption)
☑️ Users can request data deletion
☑️ Users can export their data

Data retention:
- Financial data: Stored locally until app deletion
- Cloud backup: User-controlled
```

**Apple App Store > Privacy:**
```
Data Used to Track You:
☐ None

Data Linked to You:
☑️ Financial Info (stored locally only)
☑️ Email (optional, for cloud backup)

Data Not Linked to You:
☑️ Usage Data (anonymous analytics)
☑️ Advertising Data (Free tier, non-personalized by default)
```

---

## 1️⃣1️⃣ 🧭 Threat Model (Tehdit Modeli)

| Threat | Attack Vector | Likelihood | Impact | Risk | Mitigation |
|--------|---------------|------------|--------|------|------------|
| **API Key Extraction** | Reverse-engineer APK with jadx | High | Critical | **CRITICAL** | ✅ No keys in APK, backend proxy, ProGuard |
| **MITM Attack** | Intercept network traffic | Medium | High | **HIGH** | ✅ SSL pinning, HTTPS only |
| **Premium Bypass** | Patch APK to skip license check | High | High | **HIGH** | ✅ Server-side validation, RevenueCat |
| **Replay Attack** | Reuse captured tokens | Medium | Medium | **MEDIUM** | ✅ Nonce + timestamp + signature |
| **Data Theft** | Stolen/lost device | Medium | Medium | **MEDIUM** | ✅ Biometric lock, DB encryption |
| **Root/Jailbreak** | Modified OS to bypass security | Low | Medium | **LOW** | ✅ Detection + graceful degradation |
| **Ad Fraud** | Fake impressions | Low | Low | **LOW** | ✅ Server metrics, admin dashboard |
| **SQL Injection** | Malicious input | Low | High | **MEDIUM** | ✅ Isar ORM (no raw SQL) |

---

## 1️⃣2️⃣ 📊 Risk Matrix Visualization

```
Impact →
High    │ [MITM]           [API Extract]    │ CRITICAL
        │ [Premium Bypass]                  │
Medium  │ [Root/JB]        [Data Theft]     │ HIGH
        │ [Replay]         [SQL Injection]  │
Low     │ [Ad Fraud]                        │ MEDIUM
        └─────────────────────────────────  │
          Low      Medium        High       ↓
                            Likelihood
```

**Priority:** Focus on **High×High (red zone)** first.

---

## 1️⃣3️⃣ 🔁 Key Rotation Runbook

### Quarterly API Key Rotation

```bash
# Week 1: Generate new keys
openai api-key create --name "cuzdanim-prod-2024-Q4"
NEW_KEY=sk-proj-NEW123...

# Week 2: Deploy backend with dual keys
export OPENAI_API_KEY_PRIMARY=$NEW_KEY
export OPENAI_API_KEY_FALLBACK=$OLD_KEY

# Backend logic:
try {
  response = await openai.call({ key: PRIMARY_KEY });
} catch (err) {
  response = await openai.call({ key: FALLBACK_KEY });
}

# Week 3: Monitor error rates (should be <1%)
# If errors spike, rollback to FALLBACK_KEY

# Week 4: Remove fallback key
unset OPENAI_API_KEY_FALLBACK

# Week 5: Revoke old key from OpenAI dashboard
openai api-key revoke sk-proj-OLD...
```

### Certificate Rotation (SSL Pinning)

```bash
# Generate new cert on server
certbot renew --force-renewal

# Get new SHA-256 pin
openssl s_client -connect api.cuzdanim.app:443 < /dev/null \
  | openssl x509 -pubkey -noout \
  | openssl pkey -pubin -outform der \
  | openssl dgst -sha256 -binary \
  | openssl enc -base64

# Update Flutter app pinned_http_client.dart with BOTH old + new pins
static final List<String> _pinnedCertificates = [
  'sha256/OLD_PIN=',  // Active (remove in 2 weeks)
  'sha256/NEW_PIN=',  // Backup (becomes active)
];

# Release app update v1.2.1

# After 2 weeks, release v1.2.2 with only NEW_PIN
```

---

## 1️⃣4️⃣ 🔍 Security Verification Tools

### Static Analysis

**MobSF (Mobile Security Framework):**
```bash
# Install MobSF
docker pull opensecurity/mobile-security-framework-mobsf
docker run -it -p 8000:8000 opensecurity/mobile-security-framework-mobsf

# Upload app-release.apk via web UI
# Review report for:
# - Hardcoded secrets
# - Insecure network config
# - Weak crypto
# - Dangerous permissions
```

**jadx (APK Decompiler):**
```bash
# Decompile APK
jadx -d output/ app-release.apk

# Search for secrets
grep -r "sk-proj" output/
grep -r "api[_-]?key" output/ -i
grep -r "password" output/ -i

# Check obfuscation quality
ls output/sources/  # Should see a/b/c.java, not com/example/cuzdanim
```

**trivy (Vulnerability Scanner):**
```bash
# Scan APK for known CVEs
trivy fs app-release.apk

# Expected output: 0 HIGH or CRITICAL vulnerabilities
```

### Dynamic Analysis

**MITM Proxy Test:**
```bash
# Setup Charles Proxy on macOS
# Install Charles root certificate on device
# Run app and attempt to use AI feature

# Expected: SSL pinning blocks connection
# "SSL Pinning failed: Connection not secure"
```

**Frida (Runtime Instrumentation):**
```bash
# Attempt to hook PremiumService.isPremiumActive()
frida -U -n Cüzdanım -l bypass-premium.js

# Expected: Difficult to hook due to obfuscation + server validation
```

---

## 1️⃣5️⃣ 🧪 Penetration Testing Checklist

### Pre-Engagement

- [ ] Scope defined (APK, backend API, no social engineering)
- [ ] Legal authorization obtained (your own app)
- [ ] Backup taken (test on staging first)

### APK Analysis

- [ ] Decompile with jadx → No secrets found
- [ ] Strings analysis → No sensitive strings
- [ ] Assets analysis → No config files with keys
- [ ] SharedPreferences → No tokens in plain text
- [ ] ProGuard → Obfuscation confirmed

### Network Testing

- [ ] MITM with Charles → SSL pinning blocks
- [ ] HTTP traffic attempt → Blocked by cleartext policy
- [ ] Replay attack → Nonce validation prevents
- [ ] Token expiry → 15-min tokens expire correctly

### Authentication

- [ ] Biometric bypass → Fails (Android Keystore required)
- [ ] Premium check → Server-side validation works
- [ ] JWT tampering → Signature verification rejects

### API Security

- [ ] Rate limiting → Enforced (5 req/min)
- [ ] SQL injection → Isar ORM prevents
- [ ] NoSQL injection → Not applicable (local Isar)
- [ ] Backend auth → JWT required for all endpoints

### Device Integrity

- [ ] Root detection → Works on rooted device
- [ ] Play Integrity → Server verifies token
- [ ] Jailbreak bypass → iOS detection works

### Data Storage

- [ ] Database encryption → Isar encrypted
- [ ] Keystore extraction → Fails (hardware-backed)
- [ ] Backup extraction → allowBackup=false
- [ ] Screenshot protection → FLAG_SECURE works

### Logging

- [ ] Logcat leaks → No sensitive data
- [ ] Crashlytics PII → Sanitized
- [ ] Backend logs → No passwords/tokens

### Final Report

```markdown
# Penetration Test Report - Cüzdanım v1.2.0

**Findings:**
- **Critical:** 0
- **High:** 0
- **Medium:** 2 (Acceptable)
- **Low:** 5 (Informational)

**Medium Findings:**
1. Root detection can be bypassed with Magisk Hide (Mitigation: Graceful degradation)
2. SSL pinning can be bypassed with Frida + custom script (Mitigation: Play Integrity blocks)

**Recommendations:**
- Consider adding certificate transparency checks
- Implement backend fraud detection (anomaly patterns)

**Overall Risk:** LOW (acceptable for production)
```

---

## 1️⃣6️⃣ 📦 Supply Chain & CI/CD Security

### Dependency Management

**pubspec.yaml:**
```yaml
# Lock versions (avoid ^ for critical packages)
dependencies:
  flutter:
    sdk: flutter
  isar: 3.1.0+1  # Exact version
  google_mobile_ads: 5.0.0  # Exact version
  http: 1.1.0  # Exact version
```

**Generate SBOM (Software Bill of Materials):**
```bash
# Install sbom-tool
brew install sbom-tool

# Generate SBOM
sbom-tool generate -b ./build/app/outputs/bundle/release/ -bc . -pn Cüzdanım -pv 1.2.0 -ps Example -nsb https://cuzdanim.app

# Output: _manifest/spdx_2.2/manifest.spdx.json
```

**Vulnerability Scanning:**
```bash
# Scan dependencies for CVEs
flutter pub outdated --json | jq '.packages[] | select(.upgradable.latest != null)'

# Use trivy for comprehensive scan
trivy fs pubspec.lock --severity HIGH,CRITICAL
```

### CI/CD Pipeline (GitHub Actions Example)

**.github/workflows/release.yml:**
```yaml
name: Release Build & Security Checks

on:
  push:
    tags:
      - 'v*'

jobs:
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.0'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run dependency audit
        run: |
          flutter pub outdated --json > outdated.json
          # Fail if critical CVEs found
          if grep -q "CRITICAL" outdated.json; then
            echo "Critical vulnerabilities found!"
            exit 1
          fi
      
      - name: Static analysis
        run: flutter analyze --fatal-infos
      
      - name: Check for secrets
        uses: trufflesecurity/trufflehog@main
        with:
          path: ./
          base: main
      
  build-release:
    needs: security-scan
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Java
        uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '17'
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
      
      - name: Build AAB
        run: flutter build appbundle --release --obfuscate --split-debug-info=./debug-info
      
      - name: Sign AAB
        uses: r0adkll/sign-android-release@v1
        with:
          releaseDirectory: build/app/outputs/bundle/release
          signingKeyBase64: ${{ secrets.SIGNING_KEY }}
          alias: ${{ secrets.KEY_ALIAS }}
          keyStorePassword: ${{ secrets.KEY_STORE_PASSWORD }}
          keyPassword: ${{ secrets.KEY_PASSWORD }}
      
      - name: Security scan APK
        run: |
          docker run --rm -v $(pwd):/apk opensecurity/mobile-security-framework-mobsf python3 /home/mobsf/Mobile-Security-Framework-MobSF/mobsf/MobSF/views.py -s /apk/build/app/outputs/bundle/release/app-release.aab
      
      - name: Upload to Play Console
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.SERVICE_ACCOUNT_JSON }}
          packageName: com.example.cuzdanim
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: internal  # internal → alpha → beta → production
```

---

## 1️⃣7️⃣ 🧯 Incident Response Plan

### Detection

**Monitoring:**
```javascript
// Backend: Alert on anomalies
if (req.ip !== user.lastKnownIp && req.ip !== user.homeIp) {
  await alerting.sendSlack({
    channel: '#security-alerts',
    message: `⚠️ Unusual IP for user ${user.id}: ${req.ip}`,
  });
}

// High rate of failed auth attempts
if (user.failedLoginAttempts > 5) {
  await db.lockUser(user.id, duration: '1h');
  await alerting.emailUser(user.email, 'Account locked due to suspicious activity');
}
```

### Containment

**Step 1: Identify Scope**
```bash
# Check affected users
SELECT user_id, COUNT(*) FROM audit_logs
WHERE action = 'premium_access' AND created_at > NOW() - INTERVAL '1 hour'
GROUP BY user_id
HAVING COUNT(*) > 100;  -- Suspicious volume

# Check compromised API keys
grep "401 Unauthorized" /var/log/nginx/access.log | wc -l
```

**Step 2: Revoke Compromised Keys**
```bash
# Rotate OpenAI API key immediately
openai api-key revoke sk-proj-COMPROMISED...
openai api-key create --name "emergency-key-2024-11-08"

# Update backend env
export OPENAI_API_KEY=sk-proj-NEW...
pm2 restart api-server
```

**Step 3: Kill Suspicious Sessions**
```javascript
// Backend: Invalidate all JWT tokens
await redis.flushdb();  // Clear token cache
await db.sessions.deleteMany({ userId: { $in: suspiciousUserIds } });
```

### Eradication

**Step 1: Patch Vulnerability**
```dart
// Example: If premium bypass was found
// Old (vulnerable):
if (appState.isPremium) { ... }

// New (secure):
final isPremium = await PurchaseService.verifyPremiumServerSide();
if (isPremium) { ... }
```

**Step 2: Release Hotfix**
```bash
# Bump version: 1.2.0 → 1.2.1
flutter build appbundle --release --build-number=121

# Emergency release (skip beta, straight to production)
fastlane supply --track production --aab build/app/outputs/bundle/release/app-release.aab
```

### Recovery

**Step 1: Force Update**
```javascript
// Backend: Version check endpoint
app.get('/api/version', (req, res) => {
  res.json({
    minVersion: '1.2.1',  // Force update
    latestVersion: '1.2.1',
    forceUpdate: true,
    message: 'Critical security update required',
  });
});
```

**Flutter:**
```dart
Future<void> checkAppVersion() async {
  final response = await http.get(Uri.parse('https://api.cuzdanim.app/v1/version'));
  final data = jsonDecode(response.body);
  
  if (data['forceUpdate'] == true) {
    final currentVersion = await PackageInfo.fromPlatform().then((info) => info.version);
    
    if (_compareVersions(currentVersion, data['minVersion']) < 0) {
      // Show non-dismissible update dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text('Güvenlik Güncellemesi Gerekli'),
          content: Text(data['message']),
          actions: [
            ElevatedButton(
              onPressed: () => _openAppStore(),
              child: Text('Güncelle'),
            ),
          ],
        ),
      );
    }
  }
}
```

### Post-Mortem

**Template (docs/INCIDENT_TEMPLATE.md):**
```markdown
# Incident Report - [Date]

## Summary
Brief description of what happened.

## Timeline
- **15:30** - Anomaly detected in logs
- **15:45** - Key compromised confirmed
- **16:00** - Key revoked, new key deployed
- **16:30** - Hotfix released (v1.2.1)
- **17:00** - All clear

## Root Cause
How did the breach occur?

## Impact
- Users affected: 0
- Data leaked: None
- Financial loss: $0

## Actions Taken
1. Revoked compromised key
2. Released hotfix
3. Forced app update

## Prevention
1. Add XYZ monitoring
2. Improve ABC logging
3. Implement DEF safeguard

## Lessons Learned
What we'll do differently next time.
```

---

## 1️⃣8️⃣ 📚 Security Resources & References

### OWASP Mobile Security

- **MASVS (Mobile Application Security Verification Standard):**
  https://github.com/OWASP/owasp-masvs
  
- **MASTG (Mobile Application Security Testing Guide):**
  https://github.com/OWASP/owasp-mastg

- **Top 10 Mobile Risks:**
  https://owasp.org/www-project-mobile-top-10/

### Flutter Security

- **Flutter Security Best Practices:**
  https://docs.flutter.dev/security

- **Android App Bundle Security:**
  https://developer.android.com/guide/app-bundle/app-security

### Tools

- **MobSF:** https://github.com/MobSF/Mobile-Security-Framework-MobSF
- **jadx:** https://github.com/skylot/jadx
- **Frida:** https://frida.re/
- **Charles Proxy:** https://www.charlesproxy.com/
- **trivy:** https://github.com/aquasecurity/trivy

---

## ✅ Quick Security Checklist

**Before Production:**
- [ ] No API keys in APK (verified with jadx)
- [ ] Backend proxy for all paid APIs
- [ ] SSL pinning implemented & tested
- [ ] ProGuard/R8 enabled
- [ ] Biometric lock tested
- [ ] Database encryption verified
- [ ] Premium validation server-side
- [ ] Play Integrity API integrated
- [ ] Root/jailbreak detection working
- [ ] Logs sanitized (no PII)
- [ ] GDPR consent implemented
- [ ] Privacy Policy updated
- [ ] Incident response plan documented
- [ ] Key rotation schedule active
- [ ] SBOM generated
- [ ] Vulnerability scan passed (0 CRITICAL)

---

**Last Updated:** November 8, 2024  
**Next Review:** Before each major release  
**Owner:** Security Team

**Status:** ✅ **PRODUCTION-READY**

---

*"Security is not a feature, it's a foundation."*

