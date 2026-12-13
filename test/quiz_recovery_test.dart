import 'dart:math';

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

Word _word(String id, String korean, String vietnamese) => Word(
  id: id,
  korean: korean,
  vietnamese: vietnamese,
  koreanPronunciation: '',
  vietnamesePronunciation: '',
  category: 'quiz fixture',
  imagePath: 'assets/images/drink/drink_001.png',
);

final _water = _word('quiz.water', '물', 'Nước');
final _waterAlias = _word('quiz.water.alias', ' 물 ', ' Nước ');
final _rice = _word('quiz.rice', '밥', 'Cơm');
final _tea = _word('quiz.tea', '차', 'Trà');
final _coffee = _word('quiz.coffee', '커피', 'Cà phê');
final _blankKorean = _word('quiz.blank.ko', '  ', 'Trống');
final _blankVietnamese = _word('quiz.blank.vi', '빈칸', '  ');
final _words = [_water, _rice, _tea, _coffee];

const _protectedLists = <String, List<String>>{
  LearningStatsKeys.favoriteWordIds: ['legacy.favorite'],
  LearningStatsKeys.recentWordIds: ['legacy.recent'],
  LearningStatsKeys.quizWrongIds: ['legacy.quiz'],
  LearningStatsKeys.writingWrongIds: ['legacy.writing'],
  LearningStatsKeys.favoriteWordIdsV2: ['fixture.favorite'],
  LearningStatsKeys.recentWordIdsV2: ['fixture.recent'],
  LearningStatsKeys.writingWrongIdsV2: ['fixture.writing'],
};

class _Words extends WordRepository {
  _Words(this.words);

  final List<Word> words;

  @override
  Future<List<Word>> loadWords() async => words;
}

Future<void> _openQuiz(
  WidgetTester tester,
  List<Word> words,
  LearningDirection direction,
) async {
  final state = AppState(
    wordRepository: _Words(words),
    favoriteService: FavoriteService(),
  );
  addTearDown(state.dispose);
  await state.initialize();
  await tester.pumpWidget(
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        home: Scaffold(body: QuizScreen(direction: direction)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in LearningDirection.values) {
    group(direction.name, () {
      test('filters blank terms and duplicate labels without merging IDs', () {
        final input = [
          _blankKorean,
          _water,
          _waterAlias,
          _rice,
          _tea,
          _coffee,
          _blankVietnamese,
        ];
        final seenQuestionIds = <String>{};
        for (var seed = 0; seed < 24; seed++) {
          final round = QuizQuestionGenerator(
            random: Random(seed),
          ).createRound(input, direction)!;
          seenQuestionIds.add(round.question.id);
          expect(round.options.map((word) => word.id).toSet(), hasLength(4));
          expect(
            round.options.singleWhere((word) => word.id == round.question.id),
            same(round.question),
          );
          expect(round.options, isNot(contains(_blankKorean)));
          expect(round.options, isNot(contains(_blankVietnamese)));
          expect(
            round.options
                .map((word) => word.answerText(direction).trim())
                .toSet(),
            _words.map((word) => word.answerText(direction)).toSet(),
          );
        }
        expect(seenQuestionIds, containsAll([_water.id, _waterAlias.id]));
      });

      test('returns no round when fewer than four display answers remain', () {
        expect(
          QuizQuestionGenerator().createRound([
            _water,
            _waterAlias,
            _rice,
            _tea,
            _blankKorean,
            _blankVietnamese,
          ], direction),
          isNull,
        );
      });

      for (final correct in [true, false]) {
        testWidgets(
          'shows feedback and saves IDs for ${correct ? 'correct' : 'wrong'} answers',
          (tester) async {
            const otherId = 'quiz.previous.wrong';
            final priorWrong = [
              otherId,
              if (correct) ..._words.map((word) => word.id),
            ];
            SharedPreferences.setMockInitialValues({
              ..._protectedLists,
              LearningStatsKeys.quizWrongIdsV2: priorWrong,
            });
            await _openQuiz(tester, _words, direction);
            final question = _words.singleWhere(
              (word) =>
                  find.text(word.questionText(direction)).evaluate().isNotEmpty,
            );
            expect(
              tester
                  .widgetList<ListTile>(find.byType(ListTile))
                  .map((tile) => (tile.title as Text).data),
              unorderedEquals(_words.map((word) => word.answerText(direction))),
            );
            final option = correct
                ? question
                : _words.firstWhere((word) => word != question);
            final target = find.widgetWithText(
              ListTile,
              option.answerText(direction),
            );
            await tester.ensureVisible(target);
            await tester.tap(target);
            await tester.pumpAndSettle();

            expect(
              find.text(correct ? 'Chính xác!' : 'Tiếc quá. Hãy thử lại.'),
              findsOneWidget,
            );
            final preferences = await SharedPreferences.getInstance();
            expect(
              preferences.getStringList(LearningStatsKeys.quizWrongIdsV2),
              correct
                  ? priorWrong.where((id) => id != question.id).toList()
                  : [question.id, otherId],
            );
            for (final entry in _protectedLists.entries) {
              expect(
                preferences.getStringList(entry.key),
                entry.value,
                reason: entry.key,
              );
            }
          },
        );
      }
    });
  }

  testWidgets('shows the empty state for an unplayable word pool', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _openQuiz(tester, [
      _water,
      _waterAlias,
      _rice,
      _tea,
    ], LearningDirection.koreanToVietnamese);
    expect(find.text('Không đủ từ để tạo câu đố.'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
