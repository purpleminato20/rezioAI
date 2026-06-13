# Backend Entegrasyonu Kılavuzu

## 1. Backend Sunucusu Kurulumu

### Mevcut Backend
REZIO backend sunucusu: `/home/ubuntu/rezervasyon-asistani`

**Başlangıç:**
```bash
cd /home/ubuntu/rezervasyon-asistani
pnpm dev
```

**API Endpoint:** `http://127.0.0.1:3000`

## 2. tRPC Router Yapısı

### Mevcut Endpoint'ler

```typescript
// Messaging
POST /trpc/messaging.sendMessage
POST /trpc/messaging.getConversation
POST /trpc/messaging.listConversations

// Booking
POST /trpc/booking.createReservation
POST /trpc/booking.updateReservation
POST /trpc/booking.listReservations
POST /trpc/booking.checkAvailability

// Business
GET /trpc/business.getProfile
POST /trpc/business.updateProfile
GET /trpc/business.getServices
POST /trpc/business.createService

// Integration
POST /trpc/integration.connectWhatsApp
POST /trpc/integration.connectGoogle
GET /trpc/integration.getStatus
```

## 3. Flutter'da API Entegrasyonu

### API Service Kullanımı

```dart
import 'services/api_service.dart';

// Mesaj gönder
try {
  final response = await ApiService.post(
    '/rezio/webhook',
    body: {
      'message': 'Merhaba',
      'userId': 'user-123',
    },
  );
  print('Response: ${response['response']}');
} on ApiException catch (e) {
  print('Error: ${e.message}');
}

// Rezervasyon oluştur
try {
  final response = await ApiService.post(
    '/trpc/booking.createReservation',
    body: {
      'serviceId': 'svc-1',
      'date': '2024-03-15T14:00:00Z',
      'customerName': 'John Doe',
      'customerPhone': '+90 555 123 4567',
    },
  );
  print('Reservation ID: ${response['id']}');
} on ApiException catch (e) {
  print('Error: ${e.message}');
}
```

## 4. WhatsApp Webhook Entegrasyonu

### Webhook Endpoint
```
POST http://127.0.0.1:3000/rezio/webhook
```

### Request Format
```json
{
  "message": "Merhaba, bir randevu almak istiyorum",
  "userId": "user-123",
  "timestamp": "2024-03-15T10:30:00Z",
  "platform": "whatsapp"
}
```

### Response Format
```json
{
  "response": "Hangi hizmeti almak istiyorsunuz?",
  "action": {
    "type": "select_service",
    "label": "Hizmet Seç"
  },
  "data": {
    "conversationId": "conv-123",
    "state": "SELECTING_SERVICE"
  }
}
```

## 5. Google Takvim Entegrasyonu

### OAuth Flow
```dart
import 'package:google_sign_in/google_sign_in.dart';

final googleSignIn = GoogleSignIn(
  scopes: [
    'https://www.googleapis.com/auth/calendar',
  ],
);

// Login
final account = await googleSignIn.signIn();
final auth = await account?.authentication;

// Access Token
final accessToken = auth?.accessToken;
```

### Takvim Etkinliği Oluştur
```dart
final response = await ApiService.post(
  '/trpc/integration.createCalendarEvent',
  body: {
    'title': 'Haircut - John Doe',
    'startTime': '2024-03-15T14:00:00Z',
    'endTime': '2024-03-15T14:30:00Z',
    'description': 'Service: Haircut\nPhone: +90 555 123 4567',
    'accessToken': accessToken,
  },
);
```

## 6. ChatGPT AI Asistan Entegrasyonu

### Mesaj İşleme
```dart
// User mesajı gönder
final response = await ApiService.post(
  '/rezio/webhook',
  body: {
    'message': 'Pazartesi 14:00'de randevu almak istiyorum',
    'userId': 'user-123',
    'conversationId': 'conv-123',
  },
);

// AI Response
final aiResponse = response['response']; // "Pazartesi 14:00'de randevu onaylandı"
final intent = response['intent']; // "confirm_booking"
```

### Desteklenen Intent'ler
- `greeting` - Selamlaşma
- `select_service` - Hizmet seçimi
- `select_date` - Tarih seçimi
- `confirm_booking` - Rezervasyon onayı
- `cancel_booking` - Rezervasyon iptal
- `check_availability` - Müsaitlik kontrolü
- `get_info` - Bilgi isteme

## 7. Çok Dilli Destek

### Dil Tespit
```dart
// Backend otomatik olarak dili tespit eder
// Desteklenen diller: TR, EN, DE, FR, RU
final response = await ApiService.post(
  '/rezio/webhook',
  body: {
    'message': 'I would like to book an appointment',
    'userId': 'user-123',
    // Dil otomatik tespit edilir
  },
);

// Response aynı dilde verilir
// "I have confirmed your appointment for Monday at 2:00 PM"
```

## 8. Error Handling

### Retry Logic
API Service otomatik olarak retry yapar:
- Max 3 retry
- 2 saniye delay
- Sadece 500 hatalarında retry

```dart
try {
  final response = await ApiService.post(endpoint, body: body);
} on ApiException catch (e) {
  if (e.statusCode == 401) {
    // Unauthorized - refresh token
  } else if (e.statusCode == 404) {
    // Not found
  } else if (e.statusCode == 500) {
    // Server error - already retried 3 times
  }
}
```

## 9. Offline Mode

### Mesaj Caching
```dart
import 'services/message_queue_service.dart';

// Çevrimdışı olduğunda mesaj kaydedilir
if (!appState.isOnline) {
  await MessageQueueService.queueMessage(message);
}

// Online olunca otomatik senkronize edilir
_syncPendingMessages();
```

## 10. Testing

### Backend Test Komutları
```bash
# Backend başlat
cd /home/ubuntu/rezervasyon-asistani
pnpm dev

# Webhook test et
curl -X POST http://127.0.0.1:3000/rezio/webhook \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Merhaba",
    "userId": "test-user"
  }'

# tRPC endpoint test et
curl -X POST http://127.0.0.1:3000/trpc/booking.listReservations \
  -H "Content-Type: application/json" \
  -d '{"businessId": "biz-1"}'
```

### Flutter Test
```bash
# API Service testleri
flutter test test/api_service_test.dart

# AppState testleri
flutter test test/app_state_test.dart

# Tüm testler
flutter test
```

## 11. Environment Variables

### .env Dosyası
```bash
# Backend
OPENAI_API_KEY=sk-...
WHATSAPP_BUSINESS_ACCOUNT_ID=...
WHATSAPP_PHONE_NUMBER_ID=...
WHATSAPP_ACCESS_TOKEN=...
GOOGLE_CLIENT_ID=...
GOOGLE_CLIENT_SECRET=...

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/rezio

# Redis (optional)
REDIS_URL=redis://localhost:6379
```

### Flutter Constants
```dart
// lib/constants/api_constants.dart
const String API_BASE_URL = 'http://127.0.0.1:3000';
const int API_TIMEOUT = 10; // seconds
const int MAX_RETRIES = 3;
```

## 12. Kaynaklar

- [tRPC Dokumentasyonu](https://trpc.io/)
- [Express.js](https://expressjs.com/)
- [Drizzle ORM](https://orm.drizzle.team/)
- [PostgreSQL](https://www.postgresql.org/)
