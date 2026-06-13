# Android Build ve Signing Kılavuzu

## 1. Keystore Oluşturma

### Adım 1: Keystore Dosyası Oluştur
```bash
keytool -genkey -v -keystore ~/rezio-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias rezio-key
```

**Sorular:**
- Keystore password: (güvenli şifre)
- Key password: (aynı şifre)
- First and last name: `REZIO`
- Organizational Unit: `Development`
- Organization: `REZIO Inc`
- City: `Istanbul`
- State: `Turkey`
- Country: `TR`

### Adım 2: Keystore Bilgilerini Kaydet
```bash
# SHA-1 Fingerprint al
keytool -list -v -keystore ~/rezio-keystore.jks -alias rezio-key

# Çıktıyı not et (Firebase için gerekli)
```

## 2. Gradle Konfigürasyonu

### Adım 1: android/key.properties Oluştur
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=rezio-key
storeFile=/Users/YOUR_USERNAME/rezio-keystore.jks
```

**NOT:** Gerçek şifreleri kullanın!

### Adım 2: android/app/build.gradle Güncelle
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

## 3. Google Play Console Ayarı

### Adım 1: Google Play Developer Account
1. [Google Play Console](https://play.google.com/console) açın
2. **Oluştur** → **Yeni uygulama**
3. Uygulama adı: `REZIO`
4. Kategori: `Lifestyle` veya `Business`
5. **Oluştur** tıklayın

### Adım 2: Uygulama Bilgileri
1. **Uygulama Bilgileri** → Açıklama, ekran görüntüleri, vb. ekleyin
2. **İçerik Derecelendirmesi** → Anket doldurun
3. **Hedef Kitle** → Yaş grubu seçin

### Adım 3: Fiyatlandırma ve Dağıtım
1. **Fiyatlandırma** → Ücretsiz seçin
2. **Ülkeler** → Dağıtım ülkeleri seçin
3. **Gizlilik Politikası** → URL ekleyin

## 4. Release Build

### Adım 1: Build Oluştur
```bash
flutter build appbundle --release
```

**Çıktı:** `build/app/outputs/bundle/release/app-release.aab`

### Adım 2: APK Oluştur (Test İçin)
```bash
flutter build apk --release --split-per-abi
```

**Çıktılar:**
- `build/app/outputs/apk/release/app-armeabi-v7a-release.apk`
- `build/app/outputs/apk/release/app-arm64-v8a-release.apk`
- `build/app/outputs/apk/release/app-x86_64-release.apk`

## 5. Google Play'e Yükleme

### Adım 1: Release Oluştur
1. Google Play Console → **Sürümler** → **Üretim**
2. **Yeni sürüm oluştur** tıklayın
3. **App Bundle veya APK'ları yükle**

### Adım 2: Bundle Yükle
1. `app-release.aab` dosyasını sürükle-bırak yapın
2. **Gözden geçir** tıklayın

### Adım 3: Sürüm Notları Ekle
1. **Sürüm notları** → Türkçe seçin
2. Sürüm notlarını yazın
3. **Kaydet** tıklayın

### Adım 4: Gönder
1. **Sürümü gözden geçir** tıklayın
2. Tüm bilgileri kontrol edin
3. **Üretim'e gönder** tıklayın

## 6. Internal Testing

### Adım 1: Test Grubu Oluştur
1. **Sürümler** → **Internal Testing**
2. **Yeni sürüm oluştur**
3. `app-release.aab` yükleyin

### Adım 2: Testers Ekle
1. **Testers** → **E-posta adresleri ekle**
2. Test yapacak kişilerin e-postalarını ekleyin
3. **Davet gönder** tıklayın

### Adım 3: Test Cihazında Yükle
1. Davet e-postasındaki linki açın
2. **Google Play'de Yükle** tıklayın
3. Uygulamayı yükleyin

## 7. Cihaza Test Yükleme

### Adım 1: Debug Build
```bash
flutter build apk --debug
```

### Adım 2: Cihaza Yükle
```bash
flutter install
```

### Adım 3: Cihazda Çalıştır
```bash
flutter run
```

## 8. Version Yönetimi

### pubspec.yaml
```yaml
version: 1.0.0+1  # 1.0.0 = version, 1 = build number
```

### android/app/build.gradle
```gradle
defaultConfig {
    versionCode 1  // Build number
    versionName "1.0.0"  // Version
}
```

### Her Release İçin
1. `versionCode` artır (+1)
2. `versionName` güncelle (1.0.0 → 1.1.0)
3. pubspec.yaml'da version güncelle
4. Build et ve yükle

## 9. Sorun Giderme

### Keystore Password Hatası
```bash
# Keystore bilgilerini kontrol et
keytool -list -v -keystore ~/rezio-keystore.jks

# key.properties dosyasını kontrol et
cat android/key.properties
```

### Build Başarısız
```bash
# Gradle cache temizle
cd android
./gradlew clean
cd ..

# Tekrar build et
flutter build apk --release -v
```

### SHA-1 Uyuşmazlığı
```bash
# Doğru SHA-1'i al
keytool -list -v -keystore ~/rezio-keystore.jks -alias rezio-key

# Firebase Console'da güncelle
```

### Signing Hatası
```bash
# Keystore dosyasının yolunu kontrol et
ls -la ~/rezio-keystore.jks

# key.properties'de doğru yol olduğundan emin ol
```

## 10. Kaynaklar

- [Google Play Console Help](https://support.google.com/googleplay/android-developer/)
- [Flutter Android Deployment](https://flutter.dev/docs/deployment/android)
- [Android Signing Documentation](https://developer.android.com/studio/publish/app-signing)
- [Gradle Build System](https://gradle.org/)
