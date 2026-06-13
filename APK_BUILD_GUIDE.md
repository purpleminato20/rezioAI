# Flutter REZIO — APK Build Kılavuzu

## 1. Ön Gereksinimler

### Bilgisayarınızda Kurulu Olması Gerekenler
- **Flutter SDK** (3.x+) — [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)
- **Android SDK** (API 21+)
- **Android Studio** veya **VS Code** + Flutter extension
- **Java Development Kit (JDK)** 11+
- **Git** (version control için)

### Kurulum Kontrol
```bash
flutter --version
flutter doctor
```

**Çıktı şöyle olmalı:**
```
Flutter 3.x.x
Android SDK version 33.0.0
Android toolchain version 33.0.0
✓ All components are installed
```

---

## 2. Proje Hazırlığı

### Adım 1: Proje Dosyalarını İndir
```bash
# rezio-flutter-final.tar.gz dosyasını indir ve aç
tar -xzf rezio-flutter-final.tar.gz
cd rezio
```

### Adım 2: Dependencies İndir
```bash
flutter pub get
```

### Adım 3: Kod Analizi
```bash
flutter analyze
```

**Beklenen Sonuç:** 7 info (deprecation warnings - güvenli)

### Adım 4: Testleri Çalıştır
```bash
flutter test
```

**Beklenen Sonuç:** Tüm testler geçmeli

---

## 3. Android Konfigürasyonu

### Adım 1: android/app/build.gradle Kontrol Et
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.rezio.app"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
}
```

### Adım 2: android/app/AndroidManifest.xml Kontrol Et
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.rezio.app">
    
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    
    <application
        android:label="REZIO"
        android:icon="@mipmap/ic_launcher">
        ...
    </application>
</manifest>
```

### Adım 3: App Icon Ayarla
```bash
# android/app/src/main/res/mipmap-* klasörlerine icon yerleştir
# Minimum: mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi
```

---

## 4. Debug APK Build

### Adım 1: Build Oluştur
```bash
flutter build apk --debug
```

**Çıktı Konumu:**
```
build/app/outputs/apk/debug/app-debug.apk
```

### Adım 2: Cihaza Yükle
```bash
flutter install
```

### Adım 3: Uygulamayı Çalıştır
```bash
flutter run
```

---

## 5. Release APK Build

### Adım 1: Keystore Oluştur
```bash
keytool -genkey -v -keystore ~/rezio-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias rezio-key
```

**Sorular:**
- Keystore password: (güvenli şifre, örn: MySecurePass123)
- Key password: (aynı şifre)
- First and last name: REZIO
- Organizational Unit: Development
- Organization: REZIO Inc
- City: Istanbul
- State: Turkey
- Country: TR

### Adım 2: android/key.properties Oluştur
```properties
storePassword=MySecurePass123
keyPassword=MySecurePass123
keyAlias=rezio-key
storeFile=/Users/YOUR_USERNAME/rezio-keystore.jks
```

**NOT:** Gerçek şifrenizi ve yolunuzu kullanın!

### Adım 3: android/app/build.gradle Güncelle
```gradle
android {
    // Keystore properties yükle
    def keystoreProperties = new Properties()
    def keystorePropertiesFile = rootProject.file('key.properties')
    if (keystorePropertiesFile.exists()) {
        keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
    }

    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### Adım 4: Release APK Build
```bash
flutter build apk --release
```

**Çıktı Konumu:**
```
build/app/outputs/apk/release/app-release.apk
```

---

## 6. Split APK Build (Boyut Optimizasyonu)

### Adım 1: Architecture'a Göre Split Build
```bash
flutter build apk --release --split-per-abi
```

**Çıktılar:**
```
build/app/outputs/apk/release/app-armeabi-v7a-release.apk
build/app/outputs/apk/release/app-arm64-v8a-release.apk
build/app/outputs/apk/release/app-x86_64-release.apk
```

**Boyutlar:**
- armeabi-v7a: ~45 MB (eski cihazlar)
- arm64-v8a: ~48 MB (modern cihazlar)
- x86_64: ~50 MB (emülatörler)

### Adım 2: Hangi APK'yı Yüklemeli?
- **Çoğu kullanıcı için:** `arm64-v8a-release.apk`
- **Eski cihazlar:** `armeabi-v7a-release.apk`
- **Emülatör:** `x86_64-release.apk`

---

## 7. App Bundle Build (Google Play için)

### Adım 1: Bundle Oluştur
```bash
flutter build appbundle --release
```

**Çıktı Konumu:**
```
build/app/outputs/bundle/release/app-release.aab
```

### Adım 2: Google Play'e Yükle
1. [Google Play Console](https://play.google.com/console) açın
2. **Sürümler** → **Üretim** → **Yeni sürüm oluştur**
3. `app-release.aab` dosyasını yükleyin
4. Sürüm notlarını yazın
5. **Sürümü gözden geçir** → **Üretim'e gönder**

---

## 8. Cihaza APK Yükleme

### Adım 1: USB Debugging Etkinleştir
1. Cihazda **Ayarlar** → **Hakkında**
2. **Build Number**'a 7 kez tap edin
3. **Geliştirici Seçenekleri** açılır
4. **USB Debugging** etkinleştir

### Adım 2: Cihazı Bağla
```bash
flutter devices
```

**Çıktı:**
```
1 connected device:
SM-G950F (mobile) • • android-arm64 • Android 11
```

### Adım 3: APK Yükle
```bash
# Debug APK
flutter install

# veya manuel
adb install build/app/outputs/apk/release/app-release.apk
```

### Adım 4: Uygulamayı Çalıştır
Cihazda **REZIO** uygulamasını bulup tap edin.

---

## 9. Sorun Giderme

### Build Başarısız
```bash
# Gradle cache temizle
cd android
./gradlew clean
cd ..

# Tekrar build et
flutter build apk --release -v
```

### Keystore Password Hatası
```bash
# Keystore bilgilerini kontrol et
keytool -list -v -keystore ~/rezio-keystore.jks -alias rezio-key

# key.properties dosyasını kontrol et
cat android/key.properties
```

### APK Yükleme Başarısız
```bash
# Eski APK'yı kaldır
adb uninstall com.rezio.app

# Tekrar yükle
adb install build/app/outputs/apk/release/app-release.apk
```

### Uygulamada Crash
```bash
# Logları göster
flutter logs

# veya adb ile
adb logcat | grep REZIO
```

---

## 10. Version Yönetimi

### pubspec.yaml Güncelle
```yaml
version: 1.0.0+1  # 1.0.0 = version, 1 = build number
```

### android/app/build.gradle Güncelle
```gradle
defaultConfig {
    versionCode 1  // Build number (her release'de +1)
    versionName "1.0.0"  // Version
}
```

### Her Release İçin
1. Version artır: `1.0.0` → `1.1.0`
2. Build number artır: `+1` → `+2`
3. Build et: `flutter build apk --release`
4. Google Play'e yükle

---

## 11. Hızlı Komut Referansı

```bash
# Kurulum kontrol
flutter doctor

# Dependencies
flutter pub get

# Testler
flutter test

# Kod analizi
flutter analyze

# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APK
flutter build apk --release --split-per-abi

# App Bundle
flutter build appbundle --release

# Cihaza yükle
flutter install

# Çalıştır
flutter run

# Logları göster
flutter logs

# Clean
flutter clean
```

---

## 12. Kaynaklar

- [Flutter Build Documentation](https://flutter.dev/docs/deployment/android)
- [Android Studio](https://developer.android.com/studio)
- [Google Play Console](https://play.google.com/console)
- [Android Signing](https://developer.android.com/studio/publish/app-signing)
- [Gradle Build System](https://gradle.org/)

---

## ✅ Checklist

- [ ] Flutter SDK kurulu
- [ ] Android SDK kurulu
- [ ] Proje dosyaları indirildi
- [ ] `flutter pub get` çalıştırıldı
- [ ] Testler geçti
- [ ] Debug APK build başarılı
- [ ] Cihazda test edildi
- [ ] Keystore oluşturuldu
- [ ] Release APK build başarılı
- [ ] Google Play'e yüklendi

---

**Başarıyla build ettikten sonra, APK dosyası cihaza yüklenebilir!**
