import 'package:flutter_test/flutter_test.dart';
import 'package:open_hotspot/core/utils/format_utils.dart';

void main() {
  group('formatBandwidth', () {
    test('formats bytes per second', () {
      expect(formatBandwidth(0), '0 B/s');
      expect(formatBandwidth(512), '512 B/s');
      expect(formatBandwidth(1023), '1023 B/s');
    });

    test('formats kilobytes per second', () {
      expect(formatBandwidth(1024), '1.0 KB/s');
      expect(formatBandwidth(1536), '1.5 KB/s');
      expect(formatBandwidth(1024 * 512), '512.0 KB/s');
    });

    test('formats megabytes per second', () {
      expect(formatBandwidth(1024 * 1024), '1.0 MB/s');
      expect(formatBandwidth(1024 * 1024 * 5.5), '5.5 MB/s');
    });

    test('formats gigabytes per second', () {
      expect(formatBandwidth(1024 * 1024 * 1024), '1.0 GB/s');
    });
  });

  group('formatDataSize', () {
    test('formats bytes', () {
      expect(formatDataSize(0), '0 B');
      expect(formatDataSize(512), '512 B');
    });

    test('formats kilobytes', () {
      expect(formatDataSize(1024), '1.0 KB');
      expect(formatDataSize(2560), '2.5 KB');
    });

    test('formats megabytes', () {
      expect(formatDataSize(1048576), '1.0 MB');
    });

    test('formats gigabytes', () {
      expect(formatDataSize(1073741824), '1.0 GB');
    });
  });

  group('formatDuration', () {
    test('formats seconds only', () {
      expect(formatDuration(const Duration(seconds: 5)), '0:00:05');
      expect(formatDuration(const Duration(seconds: 59)), '0:00:59');
    });

    test('formats minutes and seconds', () {
      expect(formatDuration(const Duration(minutes: 1, seconds: 30)), '0:01:30');
      expect(formatDuration(const Duration(minutes: 59, seconds: 59)), '0:59:59');
    });

    test('formats hours, minutes and seconds', () {
      expect(formatDuration(const Duration(hours: 1, minutes: 23, seconds: 45)), '1:23:45');
      expect(formatDuration(const Duration(hours: 10)), '10:00:00');
    });

    test('formats zero duration', () {
      expect(formatDuration(Duration.zero), '0:00:00');
    });
  });
}
