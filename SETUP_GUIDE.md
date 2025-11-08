# Cüzdanım - Kurulum ve Çalıştırma Kılavuzu

Bu dokuman, "Cüzdanım" uygulamasını yerel ortamınızda çalıştırmak için gereken adımları içerir.

## 📋 Gereksinimler

### Flutter SDK
- Flutter 3.24 veya üzeri
- Dart 3.0 veya üzeri

Flutter SDK'nın kurulu olup olmadığını kontrol edin:
```bash
flutter --version
```

Eğer kurulu değilse, [Flutter resmi sitesinden](https://flutter.dev/docs/get-started/install) indirin.

### Platform Gereksinimleri

**Android:**
- Android Studio (Flamingo | 2022.2.1 veya üzeri)
- Android SDK (API 23+)
- Java JDK 11+

**iOS (sadece macOS):**
- Xcode 15+
- CocoaPods
- iOS Simulator veya gerçek cihaz

## 🚀 Kurulum Adımları

### 1. Projeyi Klonlayın

```bash
git clone https://github.com/yourusername/cuzdanim.git
cd cuzdanim
```

### 2. Bağımlılıkları Yükleyin

```bash
flutter pub get
```

Bu komut `pubspec.yaml` dosyasındaki tüm paketleri indirecektir.

### 3. Isar Veritabanı Kodlarını Oluşturun

Isar veritabanı kullandığımız için kod oluşturucu çalıştırmanız gerekiyor:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Bu işlem birkaç dakika sürebilir. İşlem tamamlandığında `*.g.dart` dosyaları oluşturulacaktır.

### 4. Platform Yapılandırması

#### Android Yapılandırması

1. Android Studio'yu açın
2. "Tools" > "SDK Manager"
3. SDK Platforms sekmesinde Android 13 (API 33) ve Android 14 (API 34) yüklü olduğundan emin olun
4. SDK Tools sekmesinde şunları kontrol edin:
   - Android SDK Build-Tools
   - Android SDK Platform-Tools
   - Android Emulator

#### iOS Yapılandırması (macOS)

```bash
cd ios
pod install
cd ..
```

### 5. Uygulamayı Çalıştırın

#### Emulator/Simulator ile

```bash
# Android emulator veya iOS simulator başlatın
flutter emulators --launch <emulator_id>

# Uygulamayı çalıştırın
flutter run
```

#### Fiziksel Cihaz ile

1. USB Debugging'i etkinleştirin (Android)
2. Cihazı bilgisayara bağlayın
3. Cihazın tanındığından emin olun:

```bash
flutter devices
```

4. Uygulamayı çalıştırın:

```bash
flutter run
```

## 🔧 Geliştirme Araçları

### Hot Reload

Uygulama çalışırken kod değişikliklerinizi anında görmek için:
- Terminal'de: `r` tuşuna basın
- VS Code: `Ctrl + S` (kaydet)
- Android Studio: `Ctrl + \` veya `⌘ + \`

### Debug Modu

```bash
flutter run --debug
```

### Release Modu (Test için)

```bash
flutter run --release
```

## 📱 Build Alma

### Android APK

```bash
flutter build apk --release
```

APK dosyası: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (Google Play)

```bash
flutter build appbundle --release
```

AAB dosyası: `build/app/outputs/bundle/release/app-release.aab`

### iOS

```bash
flutter build ios --release
```

## 🐛 Sorun Giderme

### Problem: "Isar not found" hatası

**Çözüm:**
```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Problem: Android build hatası

**Çözüm:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### Problem: iOS CocoaPods hatası

**Çözüm:**
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter pub get
```

### Problem: "Execution failed for task ':app:checkDebugAarMetadata'"

**Çözüm:**
`android/build.gradle` dosyasında Kotlin versiyonunu güncelleyin:
```gradle
ext.kotlin_version = '1.9.0'
```

### Problem: Voice recognition çalışmıyor

**Çözüm:**
- Mikrofon izni verildiğinden emin olun
- Android emulator kullanıyorsanız, gerçek cihazda test edin
- `android/app/src/main/AndroidManifest.xml` dosyasında `RECORD_AUDIO` izninin olduğundan emin olun

## 📖 Kullanım

### İlk Başlatma

1. Uygulama ilk açılışta varsayılan kategorileri oluşturacaktır
2. Ayarlar > Dil seçeneğinden Türkçe veya İngilizce seçebilirsiniz
3. Para birimi ayarlarını yapılandırın

### İşlem Ekleme

1. Ana ekranda sağ alttaki "+" butonuna tıklayın
2. Gelir veya Gider seçin
3. Tutarı girin
4. Kategori seçin
5. İsteğe bağlı not ekleyin
6. Kaydet

### Sesli İşlem Ekleme

1. Ana ekranda mikrofon ikonuna tıklayın
2. "Bugün 120 TL market harcaması" gibi bir cümle söyleyin
3. Uygulama otomatik olarak bilgileri dolduracaktır

### AI Önerileri (Freemium)

- Ücretsiz kullanıcılar ayda 5 AI önerisi alabilir
- Premium kullanıcılar sınırsız AI desteğine sahiptir
- Ana ekranda AI kartında öneriler görüntülenir

## 🔐 Güvenlik

- Verileriniz cihazınızda yerel olarak saklanır
- Biyometrik kilit özelliğini Ayarlar'dan etkinleştirebilirsiniz
- Bulut yedekleme özelliği ileride eklenecektir

## 📞 Destek

Sorun yaşarsanız:
1. GitHub'da issue açın
2. Logları paylaşın: `flutter logs`
3. Cihaz ve Flutter versiyon bilgilerini ekleyin

## 🎨 Özelleştirme

### Tema Değiştirme
Ayarlar > Görünüm > Tema
- Açık Tema
- Koyu Tema
- Sistem (otomatik)

### Dil Değiştirme
Ayarlar > Genel > Dil
- Türkçe
- English

### Para Birimi
Ayarlar > Genel > Para Birimi
- TRY (₺)
- USD ($)
- EUR (€)
- GBP (£)

## 📊 Veri Yönetimi

### Dışa Aktarma

1. Raporlar ekranına gidin
2. Sağ üstteki indirme ikonuna tıklayın
3. CSV veya PDF (Premium) seçin
4. Paylaşmak için uygulamayı seçin

### İçe Aktarma

CSV dosyası formatı:
```
Date,Type,Category,Amount,Note,Recurring
2024-01-15,Expense,Food,120.50,Market shopping,No
2024-01-16,Income,Salary,5000,Monthly salary,Yes
```

## 🚀 İleri Seviye

### Veritabanını Görüntüleme

Isar Inspector kullanarak veritabanını inceleyebilirsiniz:

```bash
flutter run
# Tarayıcıda açılan Isar Inspector linkine tıklayın
```

### Performance Profiling

```bash
flutter run --profile
```

DevTools'u açmak için:
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

## 📝 Notlar

- Bu uygulama geliştirme aşamasındadır
- AI özellikleri stub implementasyon içerir
- Üretim için OpenAI API entegrasyonu gereklidir
- RevenueCat entegrasyonu eklenmelidir

---

İyi kullanımlar! 🎉

