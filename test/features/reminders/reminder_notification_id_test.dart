import 'package:flutter_test/flutter_test.dart';
import 'package:nottia/core/notifications/reminder_notification_service.dart';

void main() {
  group('ReminderNotificationService.notificationIdFor', () {
    test('returns the same ID for the same reminder across calls', () {
      final first = ReminderNotificationService.notificationIdFor('reminder-123');
      final second = ReminderNotificationService.notificationIdFor('reminder-123');

      expect(first, second);
    });

    test('returns a non-negative Android-compatible integer', () {
      final value = ReminderNotificationService.notificationIdFor('reminder-456');

      expect(value, inInclusiveRange(0, 0x7fffffff));
    });

    test('different reminder IDs normally map to different notification IDs', () {
      expect(
        ReminderNotificationService.notificationIdFor('reminder-123'),
        isNot(ReminderNotificationService.notificationIdFor('reminder-456')),
      );
    });
  });
}
