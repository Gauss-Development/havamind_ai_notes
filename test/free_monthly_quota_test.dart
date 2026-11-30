import 'package:flutter_test/flutter_test.dart';
import 'package:sample/core/constants/audio_notes_constants.dart';

void main() {
  test('free monthly quota fits one hour of meetings', () {
    expect(kFreeMonthlyLimitSeconds, 3600);
    expect(kFreeMonthlyLimitSeconds, greaterThan(kDebriefSuggestedDurationSeconds * 4));
    expect(kDebriefSuggestedDurationSeconds, 120);
    expect(kMaxRecordingDurationSeconds, 5400);
    // 90 min at 32 kbps must stay under the 25 MB transcription limit.
    expect(kMaxRecordingDurationSeconds * 32000 ~/ 8, lessThan(25 * 1024 * 1024));
  });
}
