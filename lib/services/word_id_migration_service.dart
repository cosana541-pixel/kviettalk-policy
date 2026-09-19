import 'package:shared_preferences/shared_preferences.dart';

import '../models/word.dart';
import '../utils/learning_stats_keys.dart';

typedef MigrationWriteHook = Future<void> Function(String key);

class WordIdMigrationService {
  const WordIdMigrationService({this.beforeWrite});

  static const int currentSchemaVersion = 2;

  static const Map<String, List<String>> _ambiguousLegacyIds =
      <String, List<String>>{
        '로비|Sảnh': <String>['word.company.lobby', 'word.hotel.lobby'],
        '복사기|Máy photocopy': <String>[
          'word.company.copier',
          'word.work.copier',
        ],
        '전화기|Điện thoại': <String>[
          'word.company.telephone',
          'word.hotel.telephone',
        ],
        '프린터|Máy in': <String>['word.company.printer', 'word.work.printer'],
      };

  final MigrationWriteHook? beforeWrite;

  Future<void> migrate(
    List<Word> words, {
    SharedPreferences? preferences,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    if (prefs.getInt(LearningStatsKeys.wordIdSchemaVersion) ==
        currentSchemaVersion) {
      return;
    }

    final explicitIds = words.map((word) => word.id).toSet();
    final legacyToExplicit = <String, List<String>>{};
    for (final word in words) {
      legacyToExplicit
          .putIfAbsent(legacyIdFor(word), () => <String>[])
          .add(word.id);
    }

    for (final entry in _ambiguousLegacyIds.entries) {
      final missingIds = entry.value
          .where((id) => !explicitIds.contains(id))
          .toList();
      if (missingIds.isNotEmpty) {
        throw StateError(
          'Legacy mapping for "${entry.key}" references missing ids: '
          '${missingIds.join(', ')}',
        );
      }
      legacyToExplicit[entry.key] = entry.value;
    }

    final unmapped = <String>[];
    final migrations = <String, String>{
      LearningStatsKeys.favoriteWordIds: LearningStatsKeys.favoriteWordIdsV2,
      LearningStatsKeys.recentWordIds: LearningStatsKeys.recentWordIdsV2,
      LearningStatsKeys.quizWrongIds: LearningStatsKeys.quizWrongIdsV2,
      LearningStatsKeys.writingWrongIds: LearningStatsKeys.writingWrongIdsV2,
    };

    for (final entry in migrations.entries) {
      final migrated = _migrateIds(
        prefs.getStringList(entry.key) ?? const <String>[],
        sourceKey: entry.key,
        explicitIds: explicitIds,
        legacyToExplicit: legacyToExplicit,
        unmapped: unmapped,
      );
      await _setStringList(prefs, entry.value, migrated);
    }

    await _setStringList(prefs, LearningStatsKeys.unmappedWordIdsV1, unmapped);
    await _beforeWrite(LearningStatsKeys.wordIdSchemaVersion);
    final versionSaved = await prefs.setInt(
      LearningStatsKeys.wordIdSchemaVersion,
      currentSchemaVersion,
    );
    if (!versionSaved) {
      throw StateError('Failed to save the word id schema version.');
    }
  }

  static String legacyIdFor(Word word) => '${word.korean}|${word.vietnamese}';

  List<String> _migrateIds(
    List<String> sourceIds, {
    required String sourceKey,
    required Set<String> explicitIds,
    required Map<String, List<String>> legacyToExplicit,
    required List<String> unmapped,
  }) {
    final result = <String>[];
    final seen = <String>{};

    for (final sourceId in sourceIds) {
      final targets = explicitIds.contains(sourceId)
          ? <String>[sourceId]
          : legacyToExplicit[sourceId];
      if (targets == null) {
        unmapped.add('$sourceKey::$sourceId');
        continue;
      }

      for (final target in targets) {
        if (seen.add(target)) {
          result.add(target);
        }
      }
    }

    return result;
  }

  Future<void> _setStringList(
    SharedPreferences preferences,
    String key,
    List<String> value,
  ) async {
    await _beforeWrite(key);
    final saved = await preferences.setStringList(key, value);
    if (!saved) {
      throw StateError('Failed to save SharedPreferences key "$key".');
    }
  }

  Future<void> _beforeWrite(String key) async {
    await beforeWrite?.call(key);
  }
}
