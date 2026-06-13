# iOS Build ve Signing Kılavuzu

## 1. Xcode Açma

```bash
cd rezio
open ios/Runner.xcworkspace
```

**NOT:** `Runner.xcworkspace` kullanın, `Runner.xcodeproj` değil!

## 2. Signing Certificate Oluşturma

### Adım 1: Apple Developer Account
1. [Apple Developer](https://developer.apple.com/) hesabınıza giriş yapın
2. **Certificates, Identifiers & Profiles** → **Certificates**
3. **+** tıklayın → **iOS App Development** seçin
4. **Continue** → CSR dosyasını upload edin
5. Certificate'ı indirin ve Keychain'e ekleyin

### Adım 2: Provisioning Profile
1. **Identifiers** → **+** tıklayın
2. **App IDs** seçin
3. Bundle ID: `com.rezio.app`
4. Capabilities: Push Notifications, Sign in with Apple
5. **Continue** → **Register**

### Adım 3: Development Provisioning Profile
1. **Profiles** → **+** tıklayın
2. **iOS App Development** seçin
3. App ID seçin
4. Certificate seçin
5. Devices seçin (test cihazları)
6. Profile adı: `REZIO Development`
7. Download edin

### Adım 4: Distribution Provisioning Profile
1. **Profiles** → **+** tıklayın
2. **App Store Connect** seçin
3. App ID seçin
4. Certificate seçin
5. Profile adı: `REZIO Distribution`
6. Download edin

## 3. Xcode'da Signing Yapılandırması

### Adım 1: Team ID Ayarla
1. Xcode → Runner → **Signing & Capabilities**
2. **Team** → Apple ID'nizi seçin
3. Bundle Identifier: `com.rezio.app`

### Adım 2: Provisioning Profile Seç
1. **Provisioning Profile** → **REZIO Development**
2. Release için → **REZIO Distribution**

### Adım 3: Capabilities Ekle
1. **+ Capability** tıklayın
2. **Push Notifications** ekleyin
3. **Sign in with Apple** ekleyin (isteğe bağlı)

## 4. Development Build

### Adım 1: Simulator Build
```bash
flutter build ios --debug --simulator
```

### Adım 2: Cihaza Build
```bash
# Cihazı bağlayın
flutter devices

# Build et
flutter build ios --debug
```

### Adım 3: Xcode'dan Çalıştır
```bash
open ios/Runner.xcworkspace
# Xcode'da Play tuşuna basın
```

## 5. Release Build

### Adım 1: Build Number Güncelle
```bash
# pubspec.yaml
version: 1.0.0+1  # +1 build number
```

### Adım 2: Release Build Oluştur
```bash
flutter build ios --release
```

### Adım 3: Xcode Archive
1. Xcode → Product → **Archive**
2. Archive tamamlandığında → **Distribute App**
3. **App Store Connect** seçin
4. **Upload** tıklayın

## 6. App Store Connect'e Yükleme

### Adım 1: App Store Connect Ayarı
1. [App Store Connect](https://appstoreconnect.apple.com/) açın
2. **Uygulamalar** → **Yeni Uygulama**
3. Platform: **iOS**
4. Bundle ID: `com.rezio.app`
5. SKU: `REZIO-001`

### Adım 2: Uygulama Bilgileri
1. **Uygulama Bilgileri** → Kategori seçin
2. **Fiyatlandırma ve Dağıtım** → Ülkeleri seçin
3. **Gizlilik Politikası** URL'sini ekleyin

### Adım 3: Build Yükleme
1. **Sürümler** → **iOS**
2. **Build** → Xcode'dan yüklenen build'i seçin
3. Uygulama Gönderme Bilgileri doldurun
4. **Gönder İncelemeye** tıklayın

## 7. TestFlight Beta Testing

### Adım 1: Internal Testing
1. App Store Connect → **TestFlight**
2. **Internal Testing** → Testers ekleyin
3. Build seçin
4. Testers'a otomatik davet gönderilir

### Adım 2: External Testing
1. **External Testing** → Tester grupları oluşturun
2. Build seçin
3. Test Bilgileri doldurun
4. Apple'ın onayını bekleyin (24-48 saat)

## 8. Sorun Giderme

### Code Signing Error
```bash
# Certificates yenile
rm -rf ~/Library/Developer/Xcode/DerivedData
rm -rf ~/Library/Caches/com.apple.dt.Xcode
flutter clean
flutter pub get
flutter build ios --release
```

### Pod Install Hatası
```bash
cd ios
rm -rf Pods
rm Podfile.lock
pod repo update
pod install
cd ..
```

### Build Başarısız
```bash
# Verbose output
flutter build ios --release -v

# Xcode'dan build et
open ios/Runner.xcworkspace
# Product → Build
```

### Provisioning Profile Hatası
1. Xcode → Preferences → Accounts
2. Apple ID seçin → **Download Manual Profiles**
3. Tekrar build et

## 9. Sürüm Yönetimi

### Version Scheme
```
version: major.minor.patch+buildNumber
Örnek: 1.0.0+1
```

### pubspec.yaml Güncelleştir
```yaml
version: 1.0.0+1  # 1.0.0 = version, 1 = build number
```

### Her Release İçin
1. Version artır (1.0.0 → 1.1.0)
2. Build number artır (+1 → +2)
3. Changelog güncelleştir
4. Git commit et
5. Tag oluştur: `v1.1.0`

## 10. Kaynaklar

- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [Flutter iOS Deployment](https://flutter.dev/docs/deployment/ios)
- [Xcode Documentation](https://developer.apple.com/xcode/)
