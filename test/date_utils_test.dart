import 'package:flutter_test/flutter_test.dart';
import 'package:p023/core/utils/date_utils.dart';

void main() {
  group('AppDateUtils', () {
    test('startOfDay returns midnight', () {
      final date = DateTime(2026, 6, 25, 14, 30);
      final start = AppDateUtils.startOfDay(date);

      expect(start.year, 2026);
      expect(start.month, 6);
      expect(start.day, 25);
      expect(start.hour, 0);
      expect(start.minute, 0);
    });

    test('isSameDay compares dates correctly', () {
      final a = DateTime(2026, 6, 25, 10);
      final b = DateTime(2026, 6, 25, 22);
      final c = DateTime(2026, 6, 26, 10);

      expect(AppDateUtils.isSameDay(a, b), isTrue);
      expect(AppDateUtils.isSameDay(a, c), isFalse);
    });

    test('startOfWeek returns Monday', () {
      final wednesday = DateTime(2026, 6, 25);
      final start = AppDateUtils.startOfWeek(wednesday);

      expect(start.weekday, DateTime.monday);
    });
  });
}
