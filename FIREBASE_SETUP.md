# Firebase Konfigürasyonu

## 1. Firebase Console'da Proje Oluşturma

1. [Firebase Console](https://console.firebase.google.com/) açın
2. **Yeni Proje Oluştur** → "REZIO" adıyla proje oluşturun
3. Google Analytics etkinleştirin (isteğe bağlı)

## 2. iOS Konfigürasyonu

### Adım 1: iOS Uygulaması Ekle
1. Firebase Console → Proje Ayarları
2. **iOS uygulaması ekle** seçeneğini tıklayın
3. Bundle ID: `com.rezio.app` (app.config.ts'deki iosBundleId)
4. App Store ID: (boş bırakabilirsiniz)
5. Team ID: (Apple Developer hesabınızdan)

### Adım 2: GoogleService-Info.plist İndir
1. Firebase Console → iOS uygulaması
2. **GoogleService-Info.plist** dosyasını indirin
3. Xcode'da `ios/Runner` klasörüne sürükle-bırak yapın
4. **Copy items if needed** seçeneğini işaretleyin

### Adım 3: iOS Podfile Güncelleştir
```ruby
# ios/Podfile
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'FIREBASE_ANALYTICS_COLLECTION_ENABLED=1',
      ]
    end
  end
end
```

### Adım 4: Push Notifications Sertifikası
1. Apple Developer → Certificates, Identifiers & Profiles
2. **Identifiers** → Bundle ID seçin
3. **Push Notifications** etkinleştirin
4. Certificate oluşturun ve indirin
5. Firebase Console → Cloud Messaging → iOS
6. Sertifikayı yükleyin

## 3. Android Konfigürasyonu

### Adım 1: Android Uygulaması Ekle
1. Firebase Console → Proje Ayarları
2. **Android uygulaması ekle** seçeneğini tıklayın
3. Package name: `com.rezio.app` (app.config.ts'deki androidPackage)
4. SHA-1 fingerprint: (aşağıda oluştur)

### Adım 2: SHA-1 Fingerprint Oluştur
```bash
cd android
./gradlew signingReport
```

Çıktıdan SHA-1 değerini kopyalayın ve Firebase'e yapıştırın.

### Adım 3: google-services.json İndir
1. Firebase Console → Android uygulaması
2. **google-services.json** dosyasını indirin
3. `android/app/` klasörüne yerleştirin

### Adım 4: Android Gradle Konfigürasyonu
```gradle
// android/build.gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
  }
}

// android/app/build.gradle
apply plugin: 'com.google.gms.google-services'

dependencies {
  implementation 'com.google.firebase:firebase-messaging:23.2.1'
}
```

## 4. Flutter Konfigürasyonu

### Adım 1: Pubspec.yaml Kontrol Et
```yaml
dependencies:
  firebase_core: ^2.24.0
  firebase_messaging: ^14.6.0
```

### Adım 2: main.dart'da Firebase Başlat
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const RezioApp());
}
```

### Adım 3: Notification Handler Ekle
```dart
// lib/services/firebase_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission
    await _messaging.requestPermission();

    // Get FCM token
    final token = await _messaging.getToken();
    print('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message: ${message.notification?.title}');
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
  }

  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print('Background message: ${message.notification?.title}');
  }
}
```

## 5. Test Etme

### Adım 1: Flutter Uygulamasını Çalıştır
```bash
flutter run
```

### Adım 2: FCM Token'ı Konsola Yazdır
Uygulamayı açtığında, FCM token'ı konsola yazdırılacak.

### Adım 3: Test Mesajı Gönder
1. Firebase Console → Cloud Messaging
2. **Yeni kampanya oluştur** → **Firebase Notifications'ı kullan**
3. Başlık ve mesaj yazın
4. Hedef olarak uygulamayı seçin
5. **Gönder** tıklayın

### Adım 4: Bildirimi Kontrol Et
Uygulamada bildirimi alıp alamadığınızı kontrol edin.

## Sorun Giderme

### iOS
- **Pod install hatası**: `cd ios && pod repo update && pod install`
- **GoogleService-Info.plist bulunamadı**: Dosyayı Xcode'da Runner klasörüne ekleyin

### Android
- **google-services.json bulunamadı**: Dosyayı `android/app/` klasörüne yerleştirin
- **SHA-1 uyuşmazlığı**: `./gradlew signingReport` çalıştırıp doğru SHA-1'i kullanın

## Kaynaklar
- [Firebase Flutter Kütüphanesi](https://firebase.flutter.dev/)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [iOS Push Notifications](https://developer.apple.com/documentation/usernotifications)
