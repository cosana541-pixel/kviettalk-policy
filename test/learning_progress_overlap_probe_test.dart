import 'package:flutter_test/flutter_test.dart';
import 'package:korean_vietnamese_app/utils/learning_progress_tracker.dart';
import 'package:korean_vietnamese_app/utils/learning_stats_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('two overlapping activity writes both advance daily progress', () async {
    final date = DateTime(2026, 6, 12);
    SharedPreferences.setMockInitialValues({
      LearningStatsKeys.todayDate: '2026-06-12',
      LearningStatsKeys.todayCount: 0,
      LearningStatsKeys.totalActivityCount: 0,
    });
    final preferences = await SharedPreferences.getInstance();
    final tracker = LearningProgressTracker(preferences);
    await Future.wait([
      tracker.recordActivity(now: date),
      tracker.recordActivity(now: date),
    ]);

    final snapshot = tracker.load(now: date);
    expect({
      'todayCount': snapshot.todayCount,
      'totalActivityCount': snapshot.totalActivityCount,
    }, {'todayCount': 2, 'totalActivityCount': 2});
  });
}
