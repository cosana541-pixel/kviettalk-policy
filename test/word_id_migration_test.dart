import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:korean_vietnamese_app/data/app_state.dart';
import 'package:korean_vietnamese_app/models/word.dart';
import 'package:korean_vietnamese_app/services/favorite_service.dart';
import 'package:korean_vietnamese_app/services/word_id_migration_service.dart';
import 'package:korean_vietnamese_app/services/word_repository.dart';
import 'package:korean_vietnamese_app/utils/learning_stats_keys.dart';
import 'package:korean_vietnamese_app/utils/review_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Word> words;

  setUpAll(() async {
    words = await WordRepository().loadWords();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('all 2066 words have non-empty unique explicit ids', () {
    final ids = words.map((word) => word.id).toList();

    expect(words, hasLength(2066));
    expect(ids.every((id) => id.trim().isNotEmpty), isTrue);
    expect(ids.toSet(), hasLength(2066));
  });

  test('explicit ids remain attached when data order changes', () {
    final original = <String, String>{
      for (final word in words) word.id: word.korean,
    };
    final reordered = words.reversed.toList();
    final afterReorder = <String, String>{
      for (final word in reordered) word.id: word.korean,
    };

    expect(afterReorder, original);
  });

  test('WordRepository rejects missing and duplicate ids clearly', () {
    final repository = WordRepository();
    final validWord = <String, dynamic>{
      'id': 'word.test.valid',
      'korean': '물',
      'vietnamese': 'Nước',
      'koreanPronunciation': '물',
      'vietnamesePronunciation': '느억',
      'category': '음식',
    };
    final missingId = Map<String, dynamic>.of(validWord)..remove('id');

    expect(
      () => repository.parseWords(jsonEncode(<Object>[missingId])),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('missing a non-empty string id'),
        ),
      ),
    );
    expect(
      () => repository.parseWords(jsonEncode(<Object>[validWord, validWord])),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('Duplicate word id'),
        ),
      ),
    );
  });

  test('migrates all v1 word-id stores without deleting legacy data', () async {
    final initialValues = <String, Object>{
      LearningStatsKeys.favoriteWordIds: <String>[
        '물|Nước',
        '로비|Sảnh',
        'unknown|value',
      ],
      LearningStatsKeys.recentWordIds: <String>['로비|Sảnh', '물|Nước'],
      LearningStatsKeys.quizWrongIds: <String>['프린터|Máy in', '물|Nước'],
      LearningStatsKeys.writingWrongIds: <String>[
        '복사기|Máy photocopy',
        '전화기|Điện thoại',
      ],
    };
    SharedPreferences.setMockInitialValues(initialValues);
    final preferences = await SharedPreferences.getInstance();

    await const WordIdMigrationService().migrate(
      words,
      preferences: preferences,
    );

    expect(
      preferences.getStringList(LearningStatsKeys.favoriteWordIdsV2),
      <String>['word.food.nuoc', 'word.company.lobby', 'word.hotel.lobby'],
    );
    expect(
      preferences.getStringList(LearningStatsKeys.recentWordIdsV2),
      <String>['word.company.lobby', 'word.hotel.lobby', 'word.food.nuoc'],
    );
    expect(
      preferences.getStringList(LearningStatsKeys.quizWrongIdsV2),
      <String>['word.company.printer', 'word.work.printer', 'word.food.nuoc'],
    );
    expect(
      preferences.getStringList(LearningStatsKeys.writingWrongIdsV2),
      <String>[
        'word.company.copier',
        'word.work.copier',
        'word.company.telephone',
        'word.hotel.telephone',
      ],
    );
    expect(
      preferences.getStringList(LearningStatsKeys.unmappedWordIdsV1),
      <String>['favorite_word_ids::unknown|value'],
    );
    expect(
      preferences.getInt(LearningStatsKeys.wordIdSchemaVersion),
      WordIdMigrationService.currentSchemaVersion,
    );

    for (final entry in initialValues.entries) {
      expect(preferences.getStringList(entry.key), entry.value);
    }
  });

  test(
    'migration can retry after a partial failure and is idempotent',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        LearningStatsKeys.favoriteWordIds: <String>['물|Nước'],
        LearningStatsKeys.recentWordIds: <String>['로비|Sảnh'],
        LearningStatsKeys.quizWrongIds: <String>['프린터|Máy in'],
        LearningStatsKeys.writingWrongIds: <String>['전화기|Điện thoại'],
      });
      final preferences = await SharedPreferences.getInstance();
      var failed = false;
      final failingService = WordIdMigrationService(
        beforeWrite: (key) async {
          if (!failed && key == LearningStatsKeys.quizWrongIdsV2) {
            failed = true;
            throw StateError('simulated migration failure');
          }
        },
      );

      await expectLater(
        failingService.migrate(words, preferences: preferences),
        throwsStateError,
      );
      expect(preferences.getInt(LearningStatsKeys.wordIdSchemaVersion), isNull);

      await const WordIdMigrationService().migrate(
        words,
        preferences: preferences,
      );
      final snapshot = <String, Object?>{
        LearningStatsKeys.favoriteWordIdsV2: preferences.getStringList(
          LearningStatsKeys.favoriteWordIdsV2,
        ),
        LearningStatsKeys.recentWordIdsV2: preferences.getStringList(
          LearningStatsKeys.recentWordIdsV2,
        ),
        LearningStatsKeys.quizWrongIdsV2: preferences.getStringList(
          LearningStatsKeys.quizWrongIdsV2,
        ),
        LearningStatsKeys.writingWrongIdsV2: preferences.getStringList(
          LearningStatsKeys.writingWrongIdsV2,
        ),
      };

      await const WordIdMigrationService().migrate(
        words,
        preferences: preferences,
      );
      expect(
        preferences.getStringList(LearningStatsKeys.favoriteWordIdsV2),
        snapshot[LearningStatsKeys.favoriteWordIdsV2],
      );
      expect(
        preferences.getStringList(LearningStatsKeys.recentWordIdsV2),
        snapshot[LearningStatsKeys.recentWordIdsV2],
      );
      expect(
        preferences.getStringList(LearningStatsKeys.quizWrongIdsV2),
        snapshot[LearningStatsKeys.quizWrongIdsV2],
      );
      expect(
        preferences.getStringList(LearningStatsKeys.writingWrongIdsV2),
        snapshot[LearningStatsKeys.writingWrongIdsV2],
      );
    },
  );

  test('duplicate-context words remain independent in v2 stores', () async {
    final hotelLobby = words.singleWhere(
      (word) => word.id == 'word.hotel.lobby',
    );
    final companyLobby = words.singleWhere(
      (word) => word.id == 'word.company.lobby',
    );
    final preferences = await SharedPreferences.getInstance();
    final appState = AppState(
      wordRepository: WordRepository(),
      favoriteService: FavoriteService(),
    );
    await appState.initialize();

    await appState.toggleFavorite(hotelLobby);
    expect(appState.isFavorite(hotelLobby), isTrue);
    expect(appState.isFavorite(companyLobby), isFalse);
    await appState.toggleFavorite(companyLobby);
    expect(
      appState.favoriteWords.map((word) => word.id),
      containsAll(<String>['word.hotel.lobby', 'word.company.lobby']),
    );

    final reviewRepository = ReviewRepository(preferences);
    await reviewRepository.addRecentWord(hotelLobby);
    await reviewRepository.addRecentWord(companyLobby);
    expect(
      reviewRepository.recentWords(appState.words).map((word) => word.id),
      <String>['word.company.lobby', 'word.hotel.lobby'],
    );

    await reviewRepository.addWrongQuizWord(hotelLobby);
    await reviewRepository.addWrongQuizWord(companyLobby);
    await reviewRepository.removeWrongQuizWord(hotelLobby);
    expect(
      reviewRepository.wrongQuizWords(appState.words).map((word) => word.id),
      <String>['word.company.lobby'],
    );
  });
}
