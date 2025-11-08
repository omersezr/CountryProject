# ✅ Release Security Checklist

**App:** Cüzdanım v1.2.0  
**Date:** November 8, 2024  
**Status:** Pre-Release Security Audit

---

## 🎯 Overview / Genel Bakış

**TR**: Bu checklist, uygulamamızın production ortamına güvenli bir şekilde yayınlanması için gerekli tüm güvenlik kontrollerini içerir. **Her maddenin ✅ işaretlenmesi zorunludur.**

**EN**: This checklist contains all security controls required for safely releasing our app to production. **Every item must be checked ✅ before release.**

---

## 1️⃣ 🔐 API Keys & Secrets

### Critical (P0)
- [ ] **No hardcoded API keys in source code** (grep -r "sk-proj", "api[_-]key" returns EMPTY)
- [ ] **No API keys in .env committed to Git** (.env in .gitignore confirmed)
- [ ] **Backend proxy implemented for OpenAI API** (app → backend → OpenAI)
- [ ] **Backend proxy implemented for currency/crypto APIs** (no direct calls from app)
- [ ] **Short-lived JWT tokens (15 min expiry)** (verified in backend code)
- [ ] **Rate limiting active on backend** (5 req/min per user for AI endpoints)
- [ ] **API key rotation schedule documented** (quarterly rotation plan in place)

### Verification Commands
```bash
# Check APK for secrets
jadx -d /tmp/apk app-release.apk
grep -r "sk-proj" /tmp/apk/
grep -r "OPENAI" /tmp/apk/
grep -r "Bearer" /tmp/apk/

# Expected: No matches found
```

---

## 2️⃣ 🧱 Build & Packaging

### Critical (P0)
- [ ] **ProGuard/R8 minification enabled** (`minifyEnabled true` in build.gradle)
- [ ] **Resource shrinking enabled** (`shrinkResources true` in build.gradle)
- [ ] **Debug flags disabled** (`debuggable false`, `jniDebuggable false`)
- [ ] **No test backdoors or debug code** (search for "TODO_REMOVE", "DEBUG", "TEST_MODE")
- [ ] **Remove all print/log statements** (production logs disabled)
- [ ] **Obfuscation rules configured** (proguard-rules.pro reviewed)
- [ ] **ABI split configured** (separate APKs for arm64-v8a, armeabi-v7a)
- [ ] **Build size < 25MB** (measured and verified)

### Verification Commands
```bash
# Check minification
grep "minifyEnabled true" android/app/build.gradle

# Check APK size
ls -lh build/app/outputs/bundle/release/app-release.aab

# Check for debug code
grep -r "debugPrint\|print\(" lib/ | grep -v "//.*print"
```

---

## 3️⃣ 🌐 Network Security

### Critical (P0)
- [ ] **HTTPS enforced** (cleartextTrafficPermitted=false in network_security_config.xml)
- [ ] **SSL pinning implemented** (certificate/public key pinning active)
- [ ] **SSL pinning tested** (Charles Proxy MITM test blocked)
- [ ] **Dual certificate pins configured** (active + backup cert for rotation)
- [ ] **Certificate rotation plan active** (documented in SECURITY_HARDENING.md)
- [ ] **Backend API uses TLS 1.2+** (verified with ssllabs.com scan)
- [ ] **No mixed content** (all resources loaded over HTTPS)

### High (P1)
- [ ] **Anti-replay protection** (nonce + timestamp + signature on critical endpoints)
- [ ] **Request signing implemented** (HMAC with user secret)
- [ ] **Backend validates request signatures** (tested with curl)

### Verification Commands
```bash
# Check network config
cat android/app/src/main/res/xml/network_security_config.xml | grep cleartextTrafficPermitted

# Test SSL pinning (should FAIL)
curl -x http://localhost:8888 https://api.cuzdanim.app/v1/ai/suggest \
  -H "Authorization: Bearer test-token" \
  --insecure

# Expected: Connection blocked by pinning
```

---

## 4️⃣ 💎 Premium & Subscription Security

### Critical (P0)
- [ ] **Server-side receipt validation** (RevenueCat or custom backend)
- [ ] **Client-side premium check removed** (no `if (isPremium) { ... }` without server check)
- [ ] **Premium entitlements are JWT tokens** (short-lived, signed by backend)
- [ ] **Premium bypass test failed** (patched APK still requires server validation)
- [ ] **RevenueCat webhook configured** (listens for INITIAL_PURCHASE, RENEWAL events)
- [ ] **Premium token refresh logic** (handles 403 errors gracefully)

### High (P1)
- [ ] **Trial period enforced server-side** (7-day free trial tracked in backend)
- [ ] **Subscription cancellation tested** (premium features revoked immediately)
- [ ] **Receipt forgery test passed** (fake receipts rejected by backend)

### Verification Commands
```bash
# Test premium bypass (should FAIL)
# 1. Decompile APK
jadx -d /tmp/apk app-release.apk

# 2. Search for premium checks
grep -r "isPremium\|PREMIUM" /tmp/apk/

# 3. Attempt to patch (should be difficult due to obfuscation + server validation)

# Expected: Even if patched, backend rejects invalid tokens
```

---

## 5️⃣ 📱 Device & Integrity

### Critical (P0)
- [ ] **Play Integrity API integrated** (play_integrity package added)
- [ ] **Backend verifies integrity tokens** (server-side validation active)
- [ ] **Root/jailbreak detection implemented** (flutter_jailbreak_detection)
- [ ] **Graceful degradation on rooted devices** (soft warning, no hard block)
- [ ] **Play Integrity tested on real device** (verified with Play Console)

### High (P1)
- [ ] **Integrity check on critical endpoints** (AI, Premium, Export)
- [ ] **Fallback behavior defined** (what happens if integrity fails?)
- [ ] **Admin dashboard checks Play Integrity** (analytics endpoint protected)

### Verification Commands
```bash
# Test on rooted device
adb install app-release.apk
adb shell su -c "id"  # Verify root access

# Expected: App shows warning, degrades features (no cloud backup)
```

---

## 6️⃣ 🗄️ Local Data Security

### Critical (P0)
- [ ] **Isar database encryption enabled** (encryptionKey parameter set)
- [ ] **Encryption key in Keystore/Keychain** (flutter_secure_storage used)
- [ ] **Biometric lock tested** (Face ID, Touch ID, Fingerprint work)
- [ ] **Keystore extraction test failed** (hardware-backed keys secure)
- [ ] **Database file unreadable** (encrypted .isar file verified)

### High (P1)
- [ ] **Screenshot protection on sensitive screens** (FLAG_SECURE for transactions)
- [ ] **Clipboard cleared after copying** (financial data not persistent)
- [ ] **allowBackup disabled** (android:allowBackup=false in manifest)
- [ ] **Encryption key rotation plan** (documented procedure)

### Verification Commands
```bash
# Check database encryption
adb pull /data/data/com.example.cuzdanim/app_flutter/default.isar /tmp/
cat /tmp/default.isar

# Expected: Binary garbage (encrypted), not readable SQL

# Check keystore
adb shell run-as com.example.cuzdanim ls -la /data/data/com.example.cuzdanim/shared_prefs/

# Expected: flutter_secure_storage.xml exists, but values encrypted
```

---

## 7️⃣ 🔧 Configuration & Keys

### Critical (P0)
- [ ] **Play App Signing enrolled** (Google manages signing key)
- [ ] **Upload key secured** (not in Git, encrypted backup exists)
- [ ] **Package names separated** (dev/staging/prod use different IDs)
- [ ] **Firebase projects separated** (3 projects: dev, staging, prod)
- [ ] **SHA-1 certificates registered** (Google Cloud Console updated)
- [ ] **API key restrictions configured** (Android package + SHA-1 only)
- [ ] **google-services.json not in Git** (in .gitignore)

### High (P1)
- [ ] **Keystore password rotated** (changed from default)
- [ ] **Backup keystore stored securely** (encrypted USB drive, not cloud)
- [ ] **Key expiry monitored** (cert expires in 25+ years for Play App Signing)

### Verification Commands
```bash
# Check Play App Signing status
# Google Play Console > Setup > App Signing > "Managed by Google"

# Check gitignore
cat .gitignore | grep google-services.json

# Expected: **/google-services.json present
```

---

## 8️⃣ 📣 Ads & Analytics Security

### Critical (P0)
- [ ] **Latest AdMob SDK** (google_mobile_ads: ^5.0.0 or newer)
- [ ] **GDPR consent implemented** (ConsentDialog shown on first launch)
- [ ] **User can opt-out of personalized ads** (Settings > Privacy)
- [ ] **Admin dashboard access-controlled** (email allowlist or Firebase role)
- [ ] **No hidden dev mode** (admin access requires explicit auth)
- [ ] **Ad metrics not visible to regular users** (admin screen guarded)

### High (P1)
- [ ] **CMP configured** (Consent Management Platform for GDPR)
- [ ] **Ad fraud detection** (server-side anomaly monitoring)
- [ ] **Ad SDK security bulletins subscribed** (Google AdMob newsletter)

### Verification Commands
```bash
# Check consent dialog
# 1. Install app on fresh device
# 2. Expected: Consent dialog appears on first launch
# 3. Select "Reject personalized ads"
# 4. Verify: Ads shown but non-personalized

# Check admin access
# 1. Login as regular user (not in admin allowlist)
# 2. Navigate to Settings > About > Tap version 7 times
# 3. Expected: Access denied or password required
```

---

## 9️⃣ 🧾 Logging & Monitoring

### Critical (P0)
- [ ] **No sensitive data in logs** (grep for "password", "token", "apiKey" in logs)
- [ ] **PII sanitized in Crashlytics** (SecureLogger.log() used everywhere)
- [ ] **Production logs disabled** (debugPrint overridden to no-op)
- [ ] **Crashlytics PII scrubbing tested** (sent test crash, verified report)
- [ ] **Log retention policy** (Crashlytics: 90 days, backend: 30 days)

### High (P1)
- [ ] **Audit log for admin actions** (all admin operations logged)
- [ ] **Alert on suspicious activity** (Slack/email notification for anomalies)
- [ ] **Access logs secured** (RBAC on log access)

### Verification Commands
```bash
# Check production logs
adb logcat | grep "com.example.cuzdanim"

# Expected: No logs in release build (debugPrint disabled)

# Check Crashlytics
# Firebase Console > Crashlytics > Recent crashes
# Verify: No email addresses, no financial amounts, no tokens
```

---

## 🔟 ⚖️ Legal & Compliance

### Critical (P0)
- [ ] **Privacy Policy updated** (docs/PRIVACY_POLICY.md current)
- [ ] **Terms of Service updated** (docs/TERMS_OF_SERVICE.md current)
- [ ] **Data Safety form submitted** (Google Play Console)
- [ ] **App Privacy details submitted** (Apple App Store Connect)
- [ ] **GDPR compliance verified** (EU users can delete/export data)
- [ ] **KVKK compliance verified** (Turkey users informed of data usage)

### High (P1)
- [ ] **COPPA compliance** (no data collection from <13 year olds)
- [ ] **Cookie policy** (if web version exists)
- [ ] **Data Processing Agreement** (with Firebase, RevenueCat, etc.)

### Verification Checklist
```markdown
Google Play Console > App Content:

☑️ Data Safety:
  - Financial info collected: YES (stored locally)
  - Shared with third parties: NO
  - Encrypted in transit: YES
  - Encrypted at rest: YES
  - User can delete data: YES

☑️ Target Audience:
  - Age: 13+ (no children)

☑️ Ads:
  - Contains ads: YES (Free tier only)
  - Uses Ad ID: YES
  - Personalized ads: Optional (user consent)
```

---

## 1️⃣1️⃣ 🧪 Testing & Verification

### Static Analysis
- [ ] **MobSF scan passed** (0 CRITICAL, < 5 HIGH findings)
- [ ] **jadx decompilation reviewed** (no secrets found)
- [ ] **trivy CVE scan passed** (0 HIGH/CRITICAL vulnerabilities)
- [ ] **Flutter analyze passed** (0 errors, 0 warnings)
- [ ] **Lint checks passed** (flutter pub run flutter_lints)

### Dynamic Analysis
- [ ] **MITM test with Charles Proxy** (SSL pinning blocks)
- [ ] **Premium bypass attempt** (patching fails, server validates)
- [ ] **Replay attack test** (nonce validation works)
- [ ] **Root/jailbreak behavior** (graceful degradation works)
- [ ] **Biometric bypass attempt** (Keystore required, no bypass)

### Manual Testing
- [ ] **Install on clean device** (no previous data)
- [ ] **Onboarding flow completed** (consent dialog works)
- [ ] **AI suggestion tested** (backend proxy works, quota enforced)
- [ ] **Premium purchase tested** (RevenueCat validation works)
- [ ] **Export PDF/CSV tested** (no data leaks)
- [ ] **Cloud backup tested** (Firebase encryption works)
- [ ] **Offline mode tested** (no crashes, graceful errors)

### Penetration Testing
- [ ] **Penetration test completed** (see SECURITY_HARDENING.md § 15)
- [ ] **Findings remediated** (all HIGH/CRITICAL issues fixed)
- [ ] **Retest passed** (confirmed fixes work)

---

## 1️⃣2️⃣ 📦 Supply Chain & CI/CD

### Critical (P0)
- [ ] **SBOM generated** (Software Bill of Materials)
- [ ] **Dependency versions locked** (no ^ in pubspec.yaml for critical packages)
- [ ] **CVE scan automated in CI** (fails build on HIGH/CRITICAL)
- [ ] **Signed release artifacts** (APK/AAB signed with upload key)
- [ ] **Keystore not in CI** (uses secrets, not committed)

### High (P1)
- [ ] **CI/CD secrets rotated** (GitHub Actions secrets updated)
- [ ] **SAST in CI pipeline** (static analysis on every PR)
- [ ] **Dependency update policy** (monthly review + update)

### Verification Commands
```bash
# Generate SBOM
sbom-tool generate -b ./build/app/outputs/bundle/release/ -bc . -pn Cüzdanım -pv 1.2.0

# Scan dependencies
trivy fs pubspec.lock --severity HIGH,CRITICAL

# Expected: 0 vulnerabilities
```

---

## 1️⃣3️⃣ 🔁 Operational Security

### Critical (P0)
- [ ] **Incident response plan documented** (SECURITY_HARDENING.md § 17)
- [ ] **On-call rotation defined** (security incidents have 1h SLA)
- [ ] **Key rotation schedule active** (quarterly API key rotation)
- [ ] **Backup & recovery tested** (can restore from backup)
- [ ] **Force update mechanism tested** (version check endpoint works)

### High (P1)
- [ ] **Security monitoring active** (alerts on anomalies)
- [ ] **Post-mortem template ready** (docs/INCIDENT_TEMPLATE.md)
- [ ] **Runbook for key compromise** (step-by-step recovery)
- [ ] **Vendor security contacts** (OpenAI, Google, Firebase)

---

## ✅ Sign-Off / İmza

### Security Team
- [ ] **Security review completed** _________________________ (Name, Date)
- [ ] **All CRITICAL items checked** _________________________ (Name, Date)
- [ ] **Penetration test passed** _________________________ (Name, Date)

### Development Team
- [ ] **All code reviewed** _________________________ (Name, Date)
- [ ] **All tests passed** _________________________ (Name, Date)
- [ ] **No known security issues** _________________________ (Name, Date)

### Product Team
- [ ] **Privacy Policy approved** _________________________ (Name, Date)
- [ ] **Data Safety reviewed** _________________________ (Name, Date)
- [ ] **Compliance verified** _________________________ (Name, Date)

---

## 🚀 Final Approval

**Release Approved for Production:** ☐ YES ☐ NO

**Approval Conditions:**
- [ ] All CRITICAL (P0) items checked ✅
- [ ] All HIGH (P1) items checked ✅ or documented as acceptable risk
- [ ] Penetration test report reviewed & approved
- [ ] Legal team approved Privacy Policy & Terms
- [ ] QA team approved functional tests

**Approved By:**
- Name: _________________________
- Role: Release Manager / Security Lead
- Date: _________________________
- Signature: _________________________

---

## 📊 Security Scorecard

**Scoring:**
- CRITICAL (P0) items: **Must be 100%**
- HIGH (P1) items: **Target 100%, minimum 95%**
- MEDIUM (P2) items: **Target 90%+**

**Current Status:**
- P0: ___/52 (____%)
- P1: ___/28 (____%)
- P2: ___/15 (____%)

**Overall Security Score:** ____/95 (____%)

**Risk Level:**
- 95-100%: ✅ LOW (Ready for production)
- 85-94%: ⚠️ MEDIUM (Acceptable with documented risks)
- <85%: 🔴 HIGH (NOT READY for production)

---

## 📅 Post-Release Security Tasks

### Week 1
- [ ] Monitor crash reports (0 security-related crashes)
- [ ] Monitor backend errors (no auth failures spike)
- [ ] Review user reports (no security complaints)

### Week 2
- [ ] Check for new CVEs (trivy scan)
- [ ] Review Play Integrity violations (should be <1%)
- [ ] Audit admin actions (verify legitimate access only)

### Week 4
- [ ] Security retrospective (what went well, what to improve)
- [ ] Update this checklist (based on lessons learned)
- [ ] Schedule next security audit (quarterly)

---

## 📚 References

- **SECURITY_HARDENING.md** - Detailed security implementation guide
- **PRIVACY_POLICY.md** - User-facing privacy policy
- **TERMS_OF_SERVICE.md** - Legal terms
- **OWASP MASVS** - Mobile security standards
- **Google Play Security Best Practices** - Platform guidelines

---

**Document Version:** 1.0  
**Last Updated:** November 8, 2024  
**Next Review:** Before each major release (quarterly minimum)  
**Owner:** Security Team

---

**Status:** ⏳ **PENDING REVIEW**

*"Security is not a checklist item, it's a continuous process."*

