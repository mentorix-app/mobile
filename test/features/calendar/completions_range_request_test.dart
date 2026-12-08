import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/calendar/data/models/completions_range_request.dart';

void main() {
  test('границы периода уходят в query как RFC 3339 в UTC', () {
    final request = CompletionsRangeRequest(
      from: DateTime.utc(2026, 12, 1),
      to: DateTime.utc(2026, 12, 31, 23, 59, 59),
    );

    expect(request.toQueryParameters(), {
      'from': '2026-12-01T00:00:00.000Z',
      'to': '2026-12-31T23:59:59.000Z',
    });
  });

  test('локальное время переводится в UTC', () {
    final local = DateTime(2026, 12, 8, 10);
    final query = CompletionsRangeRequest(from: local, to: local)
        .toQueryParameters();

    expect(query['from'], local.toUtc().toIso8601String());
    expect((query['from'] as String).endsWith('Z'), isTrue);
  });
}
