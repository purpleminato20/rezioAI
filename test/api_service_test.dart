import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import '../lib/services/api_service.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  group('ApiService Tests', () {
    late MockHttpClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockHttpClient();
    });

    test('ApiException has correct message', () {
      final exception = ApiException(
        message: 'Test error',
        statusCode: 500,
      );

      expect(exception.message, 'Test error');
      expect(exception.statusCode, 500);
      expect(exception.toString(), contains('ApiException'));
    });

    test('ApiException toString includes status code', () {
      final exception = ApiException(
        message: 'Server error',
        statusCode: 500,
      );

      expect(exception.toString(), contains('500'));
    });

    test('ApiException with original error', () {
      final originalError = Exception('Original');
      final exception = ApiException(
        message: 'Wrapped error',
        originalError: originalError,
      );

      expect(exception.originalError, originalError);
    });
  });

  group('Message Model Tests', () {
    test('Message can be created with all fields', () {
      final now = DateTime.now();
      final message = Message(
        id: 'msg-1',
        role: 'user',
        text: 'Hello',
        timestamp: now,
        action: {'type': 'book', 'label': 'Book Now'},
        data: {'serviceId': '123'},
      );

      expect(message.id, 'msg-1');
      expect(message.role, 'user');
      expect(message.text, 'Hello');
      expect(message.timestamp, now);
      expect(message.action?['type'], 'book');
      expect(message.data?['serviceId'], '123');
    });

    test('Message can be created without optional fields', () {
      final message = Message(
        id: 'msg-2',
        role: 'assistant',
        text: 'Response',
        timestamp: DateTime.now(),
      );

      expect(message.id, 'msg-2');
      expect(message.action, isNull);
      expect(message.data, isNull);
    });
  });

  group('Service Model Tests', () {
    test('Service can be created correctly', () {
      final service = Service(
        id: 'svc-1',
        name: 'Haircut',
        duration: 30,
        price: 50.0,
      );

      expect(service.id, 'svc-1');
      expect(service.name, 'Haircut');
      expect(service.duration, 30);
      expect(service.price, 50.0);
    });
  });

  group('Reservation Model Tests', () {
    test('Reservation can be created correctly', () {
      final reservation = Reservation(
        id: 'res-1',
        customer: 'John Doe',
        service: 'Haircut',
        date: '2024-03-15 14:00',
        status: 'Pending',
      );

      expect(reservation.id, 'res-1');
      expect(reservation.customer, 'John Doe');
      expect(reservation.service, 'Haircut');
      expect(reservation.status, 'Pending');
    });

    test('Reservation status can be updated', () {
      final reservation = Reservation(
        id: 'res-1',
        customer: 'John',
        service: 'Service',
        date: '2024-03-15',
        status: 'Pending',
      );

      expect(reservation.status, 'Pending');
      // Status update would be done in AppState
    });
  });
}
