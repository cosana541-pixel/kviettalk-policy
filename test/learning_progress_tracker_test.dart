import 'package:flutter_test/flutter_test.dart';
import 'package:korean_vietnamese_app/utils/learning_progress_tracker.dart';
import 'package:korean_vietnamese_app/utils/learning_stats_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Use the locked preference plugin's in-memory backend to fail one write.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class _FailingPreferences extends InMemorySharedPreferencesStore {
  _FailingPreferences(super.data) : super.withData();

  final error = StateError('progress write failed');
  bool _failNextDateWrite = true;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (key == 'flutter.${LearningStatsKeys.todayDate}' && _failNextDateWrite) {
      _failNextDateWrite = false;
      throw error;
    }
    return super.setValue(valueType, key, value);
  }
}

void main() {
  final date = DateTime(2026, 6, 12);
  const dateKey = '2026-06-12';

  tearDown(() => SharedPreferences.setMockInitialValues({}));

  test('overlapping tracker instances preserve saved learning data', () async {
    SharedPreferences.setMockInitialValues({
      LearningStatsKeys.todayDate: dateKey,
      LearningStatsKeys.todayCount: 3,
      LearningStatsKeys.totalActivityCount: 17,
      LearningStatsKeys.streakCount: 4,
      LearningStatsKeys.streakLastDate: dateKey,
      LearningStatsKeys.dailyGoal: 15,
      LearningStatsKeys.quizWrongIdsV2: ['fixture.previous.wrong'],
    });
    final preferences = await SharedPreferences.getInstance();
    final tracker = LearningProgressTracker(preferences);
    await Future.wait([
      tracker.recordActivity(now: date),
      LearningProgressTracker(preferences).recordActivity(now: date),
    ]);
    await preferences.reload();

    final progress = tracker.load(now: date);
    expect(progress.todayCount, 5);
    expect(progress.totalActivityCount, 19);
    expect(progress.streakCount, 4);
    expect(progress.dailyGoal, 15);
    expect(preferences.getString(LearningStatsKeys.todayDate), dateKey);
    expect(preferences.getString(LearningStatsKeys.streakLastDate), dateKey);
    expect(preferences.getStringList(LearningStatsKeys.quizWrongIdsV2), [
      'fixture.previous.wrong',
    ]);
  });

  test('queued activities reset the daily count at midnight', () async {
    SharedPreferences.setMockInitialValues({
      LearningStatsKeys.todayDate: dateKey,
      LearningStatsKeys.todayCount: 3,
      LearningStatsKeys.totalActivityCount: 17,
      LearningStatsKeys.streakCount: 4,
      LearningStatsKeys.streakLastDate: dateKey,
    });
    final preferences = await SharedPreferences.getInstance();
    final tracker = LearningProgressTracker(preferences);
    final nextDay = DateTime(2026, 6, 13);
    expect(tracker.load(now: nextDay).todayCount, 0);

    await Future.wait([
      tracker.recordActivity(now: DateTime(2026, 6, 12, 23, 59)),
      tracker.recordActivity(now: nextDay),
      tracker.recordActivity(now: nextDay),
    ]);
    await preferences.reload();

    final progress = tracker.load(now: nextDay);
    expect(progress.todayCount, 2);
    expect(progress.totalActivityCount, 20);
    expect(progress.streakCount, 5);
    expect(preferences.getString(LearningStatsKeys.todayDate), '2026-06-13');
    expect(
      preferences.getString(LearningStatsKeys.streakLastDate),
      '2026-06-13',
    );
  });

  test('a failed write does not prevent queued or later activities', () async {
    SharedPreferences.setMockInitialValues({});
    final store = _FailingPreferences({
      'flutter.${LearningStatsKeys.todayDate}': dateKey,
      'flutter.${LearningStatsKeys.todayCount}': 3,
      'flutter.${LearningStatsKeys.totalActivityCount}': 17,
    });
    SharedPreferencesStorePlatform.instance = store;
    final preferences = await SharedPreferences.getInstance();
    final tracker = LearningProgressTracker(preferences);

    final failedWrite = expectLater(
      tracker.recordActivity(now: date),
      throwsA(same(store.error)),
    );
    final queuedWrite = tracker.recordActivity(now: date);
    await failedWrite;
    await queuedWrite;
    await tracker.recordActivity(now: date);
    await preferences.reload();

    final progress = tracker.load(now: date);
    expect(progress.todayCount, 5);
    expect(progress.totalActivityCount, 19);
  });
}
