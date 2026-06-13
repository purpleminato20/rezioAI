# REZIO iOS Build Talimatları

Bu kılavuz, REZIO Flutter uygulamasını iOS için build etmek için adım adım talimatlar sağlar.

## 📋 Ön Koşullar

- macOS 12.0 veya üzeri
- Xcode 14.0 veya üzeri
- Flutter 3.41.2+
- Cocoapods
- Apple Developer Account (App Store'a yayınlamak için)

## 🔧 Kurulum Adımları

### 1. Flutter SDK Kurulumu

```bash
# Flutter SDK'yı indir
git clone https://github.com/flutter/flutter.git -b stable

# PATH'e ekle
export PATH="$PATH:$HOME/flutter/bin"

# Flutter doktor kontrolü
flutter doctor
```

### 2. Proje Hazırlığı

```bash
# Proje dizinine git
cd rezio

# Dependencies'i indir
flutter pub get

# iOS klasörünü hazırla
flutter clean
flutter pub get
```

### 3. iOS Build Yapılandırması

#### 3.1 Xcode Ayarları

```bash
# Xcode'da projeyi aç
open ios/Runner.xcworkspace
```

**Xcode'da yapılacak ayarlar:**

1. **Signing & Capabilities**:
   - Team seçin
   - Bundle Identifier ayarlayın: `space.manus.rezio`
   - Signing Certificate seçin

2. **General**:
   - Minimum iOS Version: 12.0
   - Supported Orientations: Portrait

3. **Build Settings**:
   - iOS Deployment Target: 12.0
   - Valid Architectures: arm64, arm64e

#### 3.2 Info.plist Ayarları

`ios/Runner/Info.plist` dosyasına aşağıdakileri ekleyin:

```xml
<key>NSLocalNetworkUsageDescription</key>
<string>REZIO, yerel ağdaki backend sunucusuyla iletişim kurmak için izin gerektirir.</string>

<key>NSBonjourServiceTypes</key>
<array>
  <string>_http._tcp</string>
</array>

<key>NSCameraUsageDescription</key>
<string>REZIO, QR kod taraması için kamera izni gerektirir.</string>
```

### 4. Release Build Oluşturma

#### 4.1 Flutter ile Build

```bash
# Release build oluştur
flutter build ios --release

# Verbose mode (hata ayıklamak için)
flutter build ios --release -v
```

#### 4.2 Xcode ile Build

```bash
# Xcode'da build et
xcodebuild -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -derivedDataPath build/ios_release \
  -arch arm64 \
  build

# IPA dosyası oluştur
xcodebuild -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -derivedDataPath build/ios_release \
  -arch arm64 \
  -exportOptionsPlist ios/ExportOptions.plist \
  -archivePath build/ios_release/Runner.xcarchive \
  -exportPath build/ios_release/ipa \
  -allowProvisioningUpdates \
  archive
```

### 5. App Store'a Yayınlama

#### 5.1 App Store Connect Hazırlığı

1. [App Store Connect](https://appstoreconnect.apple.com) açın
2. Yeni app oluşturun:
   - Platform: iOS
   - Name: REZIO
   - Bundle ID: space.manus.rezio
   - SKU: rezio-001

#### 5.2 Metadata Doldurma

- **Description**: 7/24 Otomatik Rezervasyon Asistanı
- **Keywords**: rezervasyon, asistan, chatgpt, whatsapp, takvim
- **Support URL**: https://rezio.app/support
- **Privacy Policy URL**: https://rezio.app/privacy

#### 5.3 Screenshots ve Icon

- App Icon: 1024x1024 PNG
- Screenshots: 6.5" display için 1242x2688 PNG

#### 5.4 Build Upload

```bash
# Xcode Organizer'ı aç
open ios/Runner.xcworkspace

# Distribute App seçin
# App Store Connect seçin
# Automatic signing seçin
# Upload et
```

### 6. TestFlight Beta Testing

1. App Store Connect'te "TestFlight" seçin
2. Internal Testers ekleyin
3. Build'i seçin ve test etmek için gönder
4. Feedback alın ve iyileştirmeler yapın

## 🐛 Hata Giderme

### Build Hatası: "Code Signing Error"

```bash
# Signing certificate'i sıfırla
flutter clean
flutter pub get
flutter build ios --release
```

### Build Hatası: "Pod Install Failed"

```bash
# Cocoapods cache'i temizle
rm -rf ios/Pods
rm ios/Podfile.lock
flutter clean
flutter pub get
```

### Build Hatası: "Swift Compiler Error"

```bash
# Xcode build cache'i temizle
rm -rf ~/Library/Developer/Xcode/DerivedData/*
flutter clean
flutter pub get
flutter build ios --release
```

## 📊 Build Boyutu Optimizasyonu

```bash
# Release build boyutunu kontrol et
ls -lh build/ios_release/ipa/*.ipa

# Unused assets'i kaldır
flutter build ios --release --split-debug-info=build/debug_info
```

## 🔐 Güvenlik

1. **Code Signing**: Apple Developer Certificate kullanın
2. **Provisioning Profile**: Geçerli provisioning profile kullanın
3. **API Keys**: .env dosyasında sakla, git'e ekleme
4. **Backend URL**: Production URL'sini kullan

## 📝 Checklist

- [ ] Flutter SDK kurulu
- [ ] Xcode 14.0+
- [ ] Apple Developer Account
- [ ] Bundle ID ayarlandı
- [ ] Signing Certificate seçildi
- [ ] Info.plist ayarlandı
- [ ] Release build başarılı
- [ ] TestFlight'ta test edildi
- [ ] App Store metadata dolduruldu
- [ ] Screenshots yüklendi
- [ ] Privacy Policy hazırlandı

## 📚 Kaynaklar

- [Flutter iOS Build](https://flutter.dev/docs/deployment/ios)
- [App Store Connect](https://appstoreconnect.apple.com)
- [Xcode Documentation](https://developer.apple.com/xcode/)
- [TestFlight Guide](https://developer.apple.com/testflight/)

## 🆘 Destek

Sorunlarla karşılaşırsanız:

1. Flutter doctor çalıştırın: `flutter doctor -v`
2. Xcode logs kontrol edin
3. GitHub issues'ı kontrol edin
4. Apple Developer Support'a başvurun
