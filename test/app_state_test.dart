import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import '../lib/providers/app_state.dart';

void main() {
  group('AppState Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
    });

    test('Initial state is correct', () {
      expect(appState.messages, isEmpty);
      expect(appState.services, isEmpty);
      expect(appState.reservations, isEmpty);
      expect(appState.isOnline, true);
      expect(appState.userId, isNull);
    });

    test('Add message updates messages list', () async {
      final message = Message(
        id: 'test-1',
        role: 'user',
        text: 'Test message',
        timestamp: DateTime.now(),
      );

      await appState.addMessage(message);

      expect(appState.messages.length, 1);
      expect(appState.messages[0].text, 'Test message');
    });

    test('Set online status updates isOnline', () {
      appState.setOnlineStatus(false);
      expect(appState.isOnline, false);

      appState.setOnlineStatus(true);
      expect(appState.isOnline, true);
    });

    test('Set user ID updates userId', () {
      appState.setUserId('user-123');
      expect(appState.userId, 'user-123');
    });

    test('Clear error removes error message', () {
      appState.setError('Test error');
      expect(appState.errorMessage, 'Test error');

      appState.clearError();
      expect(appState.errorMessage, isNull);
    });

    test('Multiple messages are stored correctly', () async {
      final messages = [
        Message(
          id: '1',
          role: 'user',
          text: 'Message 1',
          timestamp: DateTime.now(),
        ),
        Message(
          id: '2',
          role: 'assistant',
          text: 'Message 2',
          timestamp: DateTime.now(),
        ),
        Message(
          id: '3',
          role: 'user',
          text: 'Message 3',
          timestamp: DateTime.now(),
        ),
      ];

      for (final message in messages) {
        await appState.addMessage(message);
      }

      expect(appState.messages.length, 3);
      expect(appState.messages[0].id, '1');
      expect(appState.messages[1].id, '2');
      expect(appState.messages[2].id, '3');
    });
  });
}
