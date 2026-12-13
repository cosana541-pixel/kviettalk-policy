import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korean_vietnamese_app/data/app_state.dart';
import 'package:korean_vietnamese_app/models/word.dart';
import 'package:korean_vietnamese_app/screens/quiz_screen.dart';
import 'package:korean_vietnamese_app/services/favorite_service.dart';
import 'package:korean_vietnamese_app/services/word_repository.dart';
import 'package:korean_vietnamese_app/utils/learning_direction.dart';
import 'package:korean_vietnamese_app/utils/learning_stats_keys.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Use the locked preference plugin's in-memory backend to control write order.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

List<Word> _pool(String prefix) => List.generate(
  4,
  (index) => Word(
    id: '$prefix.$index',
    korean: '항목 $prefix $index',
    vietnamese: 'answer $prefix $index',
    koreanPronunciation: '',
    vietnamesePronunciation: '',
    category: 'quiz fixture',
    imagePath: 'assets/images/drink/drink_001.png',
  ),
);

class _Words extends WordRepository {
  _Words(this.words);

  List<Word> words;

  @override
  Future<List<Word>> loadWords() async => words;
}

class _DelayedPreferences extends InMemorySharedPreferencesStore {
  _DelayedPreferences() : super.empty();

  final releaseFirstWrite = Completer<void>();
  bool firstWriteStarted = false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (key == 'flutter.${LearningStatsKeys.todayDate}' && !firstWriteStarted) {
      firstWriteStarted = true;
      await releaseFirstWrite.future;
    }
    return super.setValue(valueType, key, value);
  }
}

Future<AppState> _openQuiz(
  WidgetTester tester,
  _Words repository,
  VoidCallback onQuizAnswered,
) async {
  final state = AppState(
    wordRepository: repository,
    favoriteService: FavoriteService(),
  );
  addTearDown(state.dispose);
  await state.initialize();
  await tester.pumpWidget(
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        home: Scaffold(
          body: QuizScreen(
            direction: LearningDirection.koreanToVietnamese,
            onQuizAnswered: onQuizAnswered,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return state;
}

Word _visibleQuestion(List<Word> words) =>
    words.singleWhere((word) => find.text(word.korean).evaluate().isNotEmpty);

VoidCallback _answer(WidgetTester tester, Word option) => tester
    .widget<ListTile>(find.widgetWithText(ListTile, option.vietnamese))
    .onTap!;

void main() {
  tearDown(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('repeated callbacks accept a single answer in a round', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final words = _pool('duplicate');
    var completed = 0;
    await _openQuiz(tester, _Words(words), () => completed++);
    final question = _visibleQuestion(words);
    final wrong = _answer(
      tester,
      words.firstWhere((word) => word.id != question.id),
    );
    final correct = _answer(tester, question);

    wrong();
    wrong();
    correct();
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(completed, 1);
    expect(preferences.getInt(LearningStatsKeys.totalActivityCount), 1);
    expect(preferences.getStringList(LearningStatsKeys.quizWrongIdsV2), [
      question.id,
    ]);
  });

  testWidgets('two wrong IDs survive while both rounds await progress saves', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = _DelayedPreferences();
    SharedPreferencesStorePlatform.instance = store;
    final preferences = await SharedPreferences.getInstance();
    const formerId = 'fixture.previous.wrong';
    await preferences.setStringList(LearningStatsKeys.quizWrongIdsV2, [
      formerId,
    ]);

    final firstWords = _pool('first');
    final secondWords = _pool('second');
    final repository = _Words(firstWords);
    var completed = 0;
    final state = await _openQuiz(tester, repository, () => completed++);
    final firstQuestion = _visibleQuestion(firstWords);
    final firstWrong = _answer(
      tester,
      firstWords.firstWhere((word) => word.id != firstQuestion.id),
    );
    final nextButton = find.ancestor(
      of: find.text('Câu tiếp theo'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    await tester.ensureVisible(nextButton);
    final next = tester.widget<FilledButton>(nextButton).onPressed!;

    repository.words = secondWords;
    await state.initialize();
    firstWrong();
    next();
    await tester.pumpAndSettle();
    expect(store.firstWriteStarted, isTrue);
    expect(completed, 0);

    final secondQuestion = _visibleQuestion(secondWords);
    _answer(
      tester,
      secondWords.firstWhere((word) => word.id != secondQuestion.id),
    )();
    await tester.pumpAndSettle();
    expect(completed, 0);
    expect(preferences.getStringList(LearningStatsKeys.quizWrongIdsV2), [
      formerId,
    ]);

    store.releaseFirstWrite.complete();
    await tester.pumpAndSettle();
    final expectedIds = [secondQuestion.id, firstQuestion.id, formerId];
    expect(completed, 2);
    expect(preferences.getInt(LearningStatsKeys.todayCount), 2);
    expect(preferences.getInt(LearningStatsKeys.totalActivityCount), 2);
    expect(
      preferences.getStringList(LearningStatsKeys.quizWrongIdsV2),
      expectedIds,
    );
    expect(
      (await store.getAll())['flutter.${LearningStatsKeys.quizWrongIdsV2}'],
      expectedIds,
    );
  });
}
