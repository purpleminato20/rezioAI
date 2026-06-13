# 🚀 Flutter REZIO — APK Hızlı Build

## 30 Saniyede APK Oluştur

### Adım 1: Proje Aç
```bash
cd rezio
```

### Adım 2: Build Script'i Çalıştır
```bash
# Debug APK (test için)
./build-apk.sh debug

# Release APK (Google Play için)
./build-apk.sh release

# Split APK (boyut optimizasyonu)
./build-apk.sh split
```

### Adım 3: Tamamlandı! ✅
```
Output: build/app/outputs/apk/release/app-release.apk
```

---

## 📱 Cihaza Yükle

### USB Debugging Etkinleştir
1. Cihazda **Ayarlar** → **Hakkında**
2. **Build Number**'a 7 kez tap
3. **Geliştirici Seçenekleri** → **USB Debugging**

### Yükle ve Çalıştır
```bash
# Otomatik yükle
flutter install

# veya manuel
adb install build/app/outputs/apk/release/app-release.apk

# Çalıştır
flutter run
```

---

## 📊 Build Tipi Karşılaştırması

| Tipi | Boyut | Kullanım | Komut |
|------|-------|----------|-------|
| **Debug** | ~60 MB | Geliştirme/Test | `./build-apk.sh debug` |
| **Release** | ~48 MB | Google Play | `./build-apk.sh release` |
| **Split** | ~45 MB | Optimize | `./build-apk.sh split` |

---

## ⚡ Hızlı Komutlar

```bash
# Tüm testleri çalıştır
flutter test

# Kod analizi
flutter analyze

# Logları göster
flutter logs

# Cihazları listele
flutter devices

# Clean build
flutter clean && flutter pub get
```

---

## 🆘 Sorun Giderme

### "Flutter not found"
```bash
# Flutter SDK'yı indir
git clone https://github.com/flutter/flutter.git -b stable

# PATH'e ekle
export PATH="$PATH:$(pwd)/flutter/bin"
```

### "Keystore not found"
```bash
# Keystore oluştur
keytool -genkey -v -keystore ~/rezio-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias rezio-key

# android/key.properties oluştur
cat > android/key.properties << EOF
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=rezio-key
storeFile=/Users/YOUR_USERNAME/rezio-keystore.jks
EOF
```

### "Build başarısız"
```bash
# Cache temizle
flutter clean
flutter pub get

# Tekrar build et
./build-apk.sh release -v
```

---

## 📦 Çıktı Dosyaları

```
rezio/
├── build/app/outputs/apk/
│   ├── debug/
│   │   └── app-debug.apk (Debug - 60 MB)
│   └── release/
│       ├── app-release.apk (Release - 48 MB)
│       ├── app-armeabi-v7a-release.apk (Split - 45 MB)
│       ├── app-arm64-v8a-release.apk (Split - 48 MB)
│       └── app-x86_64-release.apk (Split - 50 MB)
└── build/app/outputs/bundle/
    └── release/
        └── app-release.aab (Google Play - 20 MB)
```

---

## ✅ Checklist

- [ ] Flutter SDK kurulu (`flutter --version`)
- [ ] Android SDK kurulu (`flutter doctor`)
- [ ] Proje dosyaları indirildi
- [ ] `flutter pub get` çalıştırıldı
- [ ] `./build-apk.sh release` başarılı
- [ ] APK dosyası oluşturuldu
- [ ] Cihazda test edildi

---

## 🎯 Sonraki Adımlar

1. **Google Play'e Yükle**
   - `app-release.aab` dosyasını kullan
   - [Google Play Console](https://play.google.com/console)

2. **TestFlight'ta Test Et**
   - `app-release.apk` dosyasını internal testing'e yükle
   - Beta testers'a davet gönder

3. **Sürüm Yönetimi**
   - pubspec.yaml'da version güncelle
   - Build number artır
   - Changelog yaz

---

**Başarıyla build ettikten sonra, APK dosyası cihaza yüklenebilir!** 🎉
