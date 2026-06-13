# REZIO - 7/24 Otomatik Rezervasyon Asistanı

Flutter ile geliştirilmiş, ChatGPT API, WhatsApp ve Google Takvim entegrasyonlu mobil rezervasyon asistanı.

## 📱 Özellikler

- **Chat Sayfası**: Gerçek zamanlı mesajlaşma, AI asistan desteği
- **Admin Panel**: Hizmetler, Rezervasyonlar ve Ayarlar yönetimi
- **Backend Entegrasyonu**: Express + tRPC API
- **Tema**: Teal/yeşil marka paleti, dark mode
- **Responsive Design**: Mobile-first, portrait orientation

## 🚀 Başlangıç

### Gereksinimler

- Flutter 3.41.2+
- Dart 3.11.0+
- iOS 12.0+ (iPhone)
- Android 5.0+ (Android)

### Kurulum

```bash
# Flutter dependencies'i indir
flutter pub get

# Kod analizi
flutter analyze

# Uygulamayı çalıştır
flutter run
```

## 🏗️ Proje Yapısı

```
rezio/
├── lib/
│   └── main.dart          # Ana uygulama (Chat + Admin Panel)
├── ios/                   # iOS konfigürasyonu
├── android/               # Android konfigürasyonu
├── pubspec.yaml           # Flutter dependencies
└── README.md              # Bu dosya
```

## 🔧 Konfigürasyon

### Backend URL

`lib/main.dart` dosyasında backend URL'sini ayarlayın:

```dart
static const String _backendUrl = 'http://127.0.0.1:3000';
```

### iOS Build

```bash
# iOS build hazırlığı
flutter build ios --release

# Xcode'da açmak için
open ios/Runner.xcworkspace
```

### Android Build

```bash
# Android build
flutter build apk --release

# Android App Bundle
flutter build appbundle --release
```

## 📋 Dependencies

- `http`: HTTP istekleri
- `intl`: Uluslararasılaştırma
- `provider`: State management
- `shared_preferences`: Yerel veri depolama
- `google_sign_in`: Google OAuth
- `uuid`: UUID üretimi

## 🔌 Backend API

REZIO uygulaması aşağıdaki backend endpoint'lerini kullanır:

- `POST /rezio/webhook`: Mesaj işleme ve AI yanıt
- `GET /api/business`: İşletme bilgileri
- `GET /api/services`: Hizmetler listesi
- `GET /api/reservations`: Rezervasyonlar
- `POST /api/reservations`: Yeni rezervasyon

## 🎨 Tema

- **Primary Color**: #0a7ea4 (Teal)
- **Background**: #151718 (Dark)
- **Surface**: #1e2022 (Dark Gray)

## 📝 Lisans

Özel proje - Tüm hakları saklıdır.

## 👨‍💻 Geliştirici

REZIO Development Team

## 📞 İletişim

Destek için: support@rezio.app
