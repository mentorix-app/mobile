import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/stickers/data/models/stickers_range_request.dart';

void main() {
  test('границы периода уходят в query датами YYYY-MM-DD без времени', () {
    final request = StickersRangeRequest(
      from: DateTime(2026, 12, 1, 15, 30),
      to: DateTime(2026, 12, 31),
    );

    expect(request.toQueryParameters(), {
      'from': '2026-12-01',
      'to': '2026-12-31',
    });
  });
}
