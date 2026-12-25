import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korean_vietnamese_app/data/app_state.dart';
import 'package:korean_vietnamese_app/models/word.dart';
import 'package:korean_vietnamese_app/screens/quiz_screen.dart';
import 'package:korean_vietnamese_app/services/favorite_service.dart';
import 'package:korean_vietnamese_app/services/word_repository.dart';
import 'package:korean_vietnamese_app/utils/learning_direction.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _koVi = LearningDirection.koreanToVietnamese;
const _viKo = LearningDirection.vietnameseToKorean;

const _knownCollisions = {
  _koVi: {'봉투', '장바구니', '영수증'},
  _viKo: {
    'Cổng lên máy bay',
    'Giỏ mua hàng',
    'Nhà hàng',
    'Phiếu giảm giá',
    'gà rán',
    'tàu chở hàng',
  },
};

void main() {
  final source =
      jsonDecode(File('assets/data/words.json').readAsStringSync())
          as List<dynamic>;
  final catalog = source
      .cast<Map<String, dynamic>>()
      .map(Word.fromJson)
      .toList();
  final imageBacked = catalog
      .where((word) => word.isAvailableForLearning)
      .toList();

  for (final direction in LearningDirection.values) {
    group(direction.name, () {
      final groups = <String, List<Word>>{};
      for (final word in catalog) {
        groups.putIfAbsent(_prompt(word, direction), () => []).add(word);
      }
      final ambiguous = groups.values
          .where((group) => _labels(group, direction).length > 1)
          .toList();

      for (final prompt in _knownCollisions[direction]!) {
        test('filters alternate choices for "$prompt"', () {
          final alreadyLinked = groups[prompt]!
              .where((word) => word.isAvailableForLearning)
              .toList();
          expect(_labels(alreadyLinked, direction), hasLength(greaterThan(1)));
          for (final question in alreadyLinked) {
            _expectSafeRound(
              question,
              imageBacked,
              catalog,
              direction,
              _labels(alreadyLinked, direction),
            );
          }
        });
      }

      test(
        'checks every ambiguous prompt with current and all-image pools',
        () {
          expect(catalog, hasLength(2066));
          expect(imageBacked, hasLength(1373));
          expect(ambiguous, hasLength(direction == _koVi ? 40 : 43));
          var currentQuestions = 0;
          var allImageQuestions = 0;
          for (final group in ambiguous) {
            final registered = _labels(group, direction);
            for (final question in group) {
              if (question.isAvailableForLearning) {
                _expectSafeRound(
                  question,
                  imageBacked,
                  catalog,
                  direction,
                  registered,
                );
                currentQuestions++;
              }
              // Every catalog word is eligible as if its image had been linked.
              _expectSafeRound(
                question,
                catalog,
                catalog,
                direction,
                registered,
              );
              allImageQuestions++;
            }
          }
          expect(currentQuestions, direction == _koVi ? 36 : 44);
          expect(allImageQuestions, direction == _koVi ? 80 : 87);
        },
      );
    });
  }

  test(
    'uses trimmed labels across IDs and keeps diacritics and category priority',
    () {
      final question = _word('bag', ' 봉투 ', ' Túi ');
      final hidden = _word('hidden', '봉투', ' Túi đựng ', imageBacked: false);
      final otherId = _word('other-id', '가방', 'Túi đựng');
      final spelling = _word('spelling', '가방끈', 'Tui đựng');
      final nearby = _word('nearby', '바구니', 'Giỏ');
      final duplicate = _word('duplicate', '다른 바구니', ' Giỏ ');
      final fallback = _word('fallback', '상자', 'Hộp', category: '기타');
      final otherCategory = _word('outsider', '수건', 'Khăn', category: '기타');
      final candidates = [
        question,
        otherId,
        fallback,
        otherCategory,
        spelling,
        nearby,
        duplicate,
      ];
      final round = QuizQuestionGenerator(
        random: _FirstThenKeepOrder(),
      ).createRound(candidates, _koVi, allWords: [...candidates, hidden])!;
      expect(round.question, same(question));
      expect(
        round.options,
        unorderedEquals([question, spelling, nearby, fallback]),
      );
      expect(_labels(round.options, _koVi), {'Túi', 'Tui đựng', 'Giỏ', 'Hộp'});
    },
  );

  test('keeps Vietnamese prompts with different diacritics distinct', () {
    final question = _word('bag', ' 봉투 ', ' Túi ');
    final otherId = _word('other-id', '종이봉투', 'Tui');
    final hidden = _word('hidden', ' 종이봉투 ', ' Túi ', imageBacked: false);
    final distinctPrompt = _word('accent', '가방', 'Tui');
    final basket = _word('basket', '장바구니', 'Giỏ');
    final box = _word('box', '상자', 'Hộp');
    final candidates = [question, otherId, distinctPrompt, basket, box];
    final round = QuizQuestionGenerator(
      random: _FirstThenKeepOrder(),
    ).createRound(candidates, _viKo, allWords: [...candidates, hidden])!;
    expect(round.question, same(question));
    expect(
      round.options,
      unorderedEquals([question, distinctPrompt, basket, box]),
    );
  });

  test(
    'skips an unplayable question but can still use its label as an option',
    () {
      final skipped = _word('skipped', '봉투', 'Túi');
      final usable = _word('usable', '가방', 'Túi đựng');
      final basket = _word('basket', '장바구니', 'Giỏ');
      final box = _word('box', '상자', 'Hộp');
      final hidden = _word('hidden', '봉투', 'Túi đựng', imageBacked: false);
      final candidates = [skipped, usable, basket, box];
      final round = QuizQuestionGenerator(
        random: _FirstThenKeepOrder(),
      ).createRound(candidates, _koVi, allWords: [...candidates, hidden])!;
      expect(round.question, same(usable));
      expect(round.options, unorderedEquals(candidates));
    },
  );

  testWidgets(
    'uses unlinked registrations and displays the existing empty state',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final candidates = [
        _word('bag', '봉투', 'Túi'),
        _word('box', '상자', 'Hộp'),
        _word('basket', '장바구니', 'Giỏ'),
        _word('strap', '끈', 'Dây'),
      ];
      final hidden = List.generate(candidates.length, (index) {
        final next = candidates[(index + 1) % candidates.length];
        return _word(
          'hidden-$index',
          candidates[index].korean,
          next.vietnamese,
          imageBacked: false,
        );
      });
      final catalog = [...candidates, ...hidden];
      expect(
        QuizQuestionGenerator().createRound(
          candidates,
          _koVi,
          allWords: catalog,
        ),
        isNull,
      );

      final appState = AppState(
        wordRepository: _Catalog(catalog),
        favoriteService: FavoriteService(),
      );
      addTearDown(appState.dispose);
      await appState.initialize();
      expect(appState.words, orderedEquals(candidates));
      expect(appState.allWords, orderedEquals(catalog));
      expect(() => appState.allWords.clear(), throwsUnsupportedError);
      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MaterialApp(
            home: Scaffold(body: QuizScreen(direction: _koVi)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không đủ từ để tạo câu đố.'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

void _expectSafeRound(
  Word question,
  List<Word> pool,
  List<Word> catalog,
  LearningDirection direction,
  Set<String> validAnswers,
) {
  final otherWords = pool.where((word) => word.id != question.id);
  bool isRegisteredAnswer(Word word) =>
      validAnswers.contains(word.answerText(direction).trim());
  // Put tempting answers first so they would be chosen without the filter.
  final candidates = [
    question,
    ...otherWords.where(isRegisteredAnswer),
    ...otherWords.where((word) => !isRegisteredAnswer(word)),
  ];
  final round = QuizQuestionGenerator(
    random: _FirstThenKeepOrder(),
  ).createRound(candidates, direction, allWords: catalog);
  final reason = '${direction.name} ${question.id} (pool size ${pool.length})';
  expect(round, isNotNull, reason: reason);
  expect(round!.question, same(question), reason: reason);
  expect(round.options, hasLength(4), reason: reason);
  expect(
    round.options.where((option) => option.id == question.id),
    hasLength(1),
  );
  final shown = _labels(round.options, direction);
  expect(shown, hasLength(4), reason: reason);
  expect(shown.intersection(validAnswers), {
    question.answerText(direction).trim(),
  }, reason: reason);
}

String _prompt(Word word, LearningDirection direction) =>
    word.questionText(direction).trim();

Set<String> _labels(Iterable<Word> words, LearningDirection direction) => {
  for (final word in words) word.answerText(direction).trim(),
};

Word _word(
  String id,
  String korean,
  String vietnamese, {
  String category = '쇼핑',
  bool imageBacked = true,
}) {
  return Word(
    id: id,
    korean: korean,
    vietnamese: vietnamese,
    koreanPronunciation: '',
    vietnamesePronunciation: '',
    category: category,
    imagePath: imageBacked ? 'assets/images/shopping/shopping_020.png' : null,
  );
}

class _Catalog extends WordRepository {
  _Catalog(this.words);

  final List<Word> words;

  @override
  Future<List<Word>> loadWords() async => words;
}

class _FirstThenKeepOrder implements Random {
  bool _first = true;

  @override
  int nextInt(int max) {
    if (_first) {
      _first = false;
      return 0;
    }
    return max - 1;
  }

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}
