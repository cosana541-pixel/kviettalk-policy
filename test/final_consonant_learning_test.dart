import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:korean_vietnamese_app/data/final_consonant_quiz.dart';
import 'package:korean_vietnamese_app/data/final_consonants.dart';
import 'package:korean_vietnamese_app/models/hangul_quiz_question.dart';
import 'package:korean_vietnamese_app/screens/final_consonant_learning_screen.dart';
import 'package:korean_vietnamese_app/screens/hangul_basics_screen.dart';
import 'package:korean_vietnamese_app/services/tts_service.dart';

void main() {
  test('final consonant data has all 16 letters in learning order', () {
    expect(finalConsonants, hasLength(16));
    expect(finalConsonants.map((item) => item.character).toList(), const [
      'ㄱ',
      'ㄲ',
      'ㄴ',
      'ㄷ',
      'ㄹ',
      'ㅁ',
      'ㅂ',
      'ㅅ',
      'ㅆ',
      'ㅇ',
      'ㅈ',
      'ㅊ',
      'ㅋ',
      'ㅌ',
      'ㅍ',
      'ㅎ',
    ]);
    expect(finalConsonants.map((item) => item.name).toList(), const [
      '국',
      '밖',
      '문',
      '곧',
      '달',
      '밤',
      '밥',
      '옷',
      '있다',
      '공',
      '낮',
      '꽃',
      '부엌',
      '밭',
      '앞',
      '히읗',
    ]);
    for (final consonant in finalConsonants) {
      expect(consonant.pronunciationGuide, isNotEmpty);
      expect(consonant.pronunciation, isNotEmpty);
      expect(consonant.ttsText, isNotEmpty);
      expect(consonant.ttsText, isNot(contains('ː')));
      expect(consonant.koreanExplanation, isNotEmpty);
      expect(consonant.vietnameseExplanation, isNotEmpty);
      expect(consonant.examples, isNotEmpty);
      expect(consonant.examples.length, lessThanOrEqualTo(2));
    }
  });

  test('all final consonants map to the seven representative sounds', () {
    expect(finalConsonantSoundGroups, hasLength(16));
    expect(finalConsonantSoundGroups.values.toSet(), const {
      'ㄱ',
      'ㄴ',
      'ㄷ',
      'ㄹ',
      'ㅁ',
      'ㅂ',
      'ㅇ',
    });
    expect(finalConsonantSoundGroups, const {
      'ㄱ': 'ㄱ',
      'ㄲ': 'ㄱ',
      'ㄴ': 'ㄴ',
      'ㄷ': 'ㄷ',
      'ㄹ': 'ㄹ',
      'ㅁ': 'ㅁ',
      'ㅂ': 'ㅂ',
      'ㅅ': 'ㄷ',
      'ㅆ': 'ㄷ',
      'ㅇ': 'ㅇ',
      'ㅈ': 'ㄷ',
      'ㅊ': 'ㄷ',
      'ㅋ': 'ㄱ',
      'ㅌ': 'ㄷ',
      'ㅍ': 'ㅂ',
      'ㅎ': 'ㄷ',
    });
  });

  test('quiz has 16 valid questions including 8 pronunciation checks', () {
    expect(finalConsonantQuizQuestions, hasLength(16));
    expect(
      finalConsonantQuizQuestions.map((question) => question.type).toSet(),
      const {
        HangulQuizQuestionType.pronunciationGuide,
        HangulQuizQuestionType.finalConsonant,
        HangulQuizQuestionType.matchingCharacter,
      },
    );
    final pronunciationQuestions = finalConsonantQuizQuestions
        .where((question) => question.prompt.contains('표준 발음'))
        .toList();
    expect(pronunciationQuestions, hasLength(8));
    expect(pronunciationQuestions.map((question) => question.correctAnswer), [
      '박',
      '옫',
      '압',
      '공',
      '문',
      '달',
      '밤',
      '히읃',
    ]);
    final correctPositions = <int>[0, 0, 0, 0];
    for (final question in finalConsonantQuizQuestions) {
      expect(question.options, hasLength(4));
      expect(question.options.toSet(), hasLength(4));
      expect(
        question.options.where((option) => option == question.correctAnswer),
        hasLength(1),
      );
      expect(question.explanation, contains('/'));
      correctPositions[question.options.indexOf(question.correctAnswer)]++;
    }
    expect(correctPositions, const [4, 4, 4, 4]);
  });

  testWidgets('Hangeul basics opens final consonants after compound vowels', (
    tester,
  ) async {
    final speechPlayer = _TestKoreanSpeechPlayer();
    _useSmallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: HangulBasicsScreen(finalConsonantSpeechPlayer: speechPlayer),
      ),
    );

    final course = find.byKey(const Key('final-consonants-course'));
    await tester.scrollUntilVisible(
      course,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('compound-vowels-course')), findsOneWidget);
    expect(find.text('Phụ âm cuối đơn'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(course);
    await tester.pumpAndSettle();
    await tester.tap(course);
    await tester.pumpAndSettle();
    expect(
      find.text(
        '16 dạng phụ âm cuối: 14 dạng đơn và 2 dạng viết lặp (ㄲ, ㅆ)\n'
        '받침 16개 (홑받침 14개·쌍받침 2개)',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('final-consonant-ㄱ')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all cards show syllables, groups and guarded TTS', (
    tester,
  ) async {
    final speechPlayer = _TestKoreanSpeechPlayer();
    _useSmallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: FinalConsonantLearningScreen(speechPlayer: speechPlayer),
      ),
    );

    expect(find.text('예시 · Ví dụ: 국'), findsOneWidget);
    expect(find.text('Âm cuối đại diện: [ㄱ]'), findsOneWidget);
    expect(find.text('국 → [국]'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('final-consonant-syllable-audio-ㄱ')),
    );
    await tester.pump();
    expect(speechPlayer.spokenTexts, const ['국']);

    await tester.tap(
      find.byKey(const ValueKey('final-consonant-syllable-audio-ㄱ')),
    );
    await tester.pump();
    expect(speechPlayer.spokenTexts, const ['국']);

    final nextAudio = find.byKey(
      const ValueKey('final-consonant-syllable-audio-ㄲ'),
    );
    await tester.scrollUntilVisible(
      nextAudio,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(nextAudio);
    await tester.pumpAndSettle();
    await tester.tap(nextAudio);
    await tester.pump();
    expect(speechPlayer.stopCalls, 1);
    expect(speechPlayer.spokenTexts, const ['국', '박']);
    speechPlayer.completeSpeech();
    await tester.pump();

    for (final consonant in finalConsonants.skip(1)) {
      final card = find.byKey(
        ValueKey('final-consonant-${consonant.character}'),
      );
      await tester.scrollUntilVisible(
        card,
        350,
        scrollable: find.byType(Scrollable).first,
      );
      expect(card, findsOneWidget);
      expect(find.text('예시 · Ví dụ: ${consonant.name}'), findsOneWidget);
      expect(
        find.byKey(
          ValueKey('final-consonant-pronunciation-${consonant.character}'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('${consonant.name} → [${consonant.pronunciation}]'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(speechPlayer.stopCalls, 2);
  });

  testWidgets('learning starts quiz and quiz shows feedback', (tester) async {
    final speechPlayer = _TestKoreanSpeechPlayer();
    _useSmallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: FinalConsonantLearningScreen(speechPlayer: speechPlayer),
      ),
    );
    final startButton = find.byKey(const Key('start-final-consonant-quiz'));
    await tester.scrollUntilVisible(
      startButton,
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    expect(find.text('Quiz phụ âm cuối đơn'), findsOneWidget);
    expect(find.text('1/16'), findsOneWidget);
    expect(_optionFinder(), findsNWidgets(4));

    _tapAnswer(tester, finalConsonantQuizQuestions.first.correctAnswer);
    await tester.pump();
    expect(find.text('Chính xác!'), findsOneWidget);
    expect(
      find.byKey(const Key('final-consonant-quiz-feedback')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('quiz completes, retries, and returns to learning', (
    tester,
  ) async {
    final speechPlayer = _TestKoreanSpeechPlayer();
    _useSmallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: FinalConsonantLearningScreen(speechPlayer: speechPlayer),
      ),
    );
    final startButton = find.byKey(const Key('start-final-consonant-quiz'));
    await tester.scrollUntilVisible(
      startButton,
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    await _completeQuiz(tester);

    expect(
      find.byKey(const Key('final-consonant-quiz-result')),
      findsOneWidget,
    );
    expect(find.text('16/16 câu đúng'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('retry-final-consonant-quiz')));
    await tester.pump();
    expect(find.text('1/16'), findsOneWidget);

    await _completeQuiz(tester);
    await tester.tap(find.byKey(const Key('back-to-final-consonant-learning')));
    await tester.pumpAndSettle();
    expect(
      find.text('Phụ âm cuối đơn và âm cuối viết lặp (ㄲ, ㅆ)'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('start-final-consonant-quiz')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _completeQuiz(WidgetTester tester) async {
  for (final question in finalConsonantQuizQuestions) {
    await tester.drag(
      find.byKey(const Key('final-consonant-quiz-question')),
      const Offset(0, 1000),
    );
    await tester.pumpAndSettle();
    final option = find.byKey(
      ValueKey('final-consonant-option-${question.correctAnswer}'),
    );
    await tester.scrollUntilVisible(
      option,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    _tapAnswer(tester, question.correctAnswer);
    await tester.pump();
    final nextButton = find.byKey(const Key('next-final-consonant-question'));
    await tester.scrollUntilVisible(
      nextButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(nextButton);
    await tester.pump();
    expect(tester.takeException(), isNull);
  }
}

void _tapAnswer(WidgetTester tester, String answer) {
  final finder = find.byKey(ValueKey('final-consonant-option-$answer'));
  tester.widget<InkWell>(finder).onTap!();
}

Finder _optionFinder() {
  return find.byWidgetPredicate(
    (widget) =>
        widget.key is ValueKey<String> &&
        ((widget.key! as ValueKey<String>).value).startsWith(
          'final-consonant-option-',
        ),
  );
}

void _useSmallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _TestKoreanSpeechPlayer implements KoreanSpeechPlayer {
  final List<String> spokenTexts = <String>[];
  Completer<void>? _speechCompleter;
  int stopCalls = 0;

  @override
  Future<void> speakKorean(String text) {
    spokenTexts.add(text);
    _speechCompleter = Completer<void>();
    return _speechCompleter!.future;
  }

  void completeSpeech() {
    _speechCompleter?.complete();
    _speechCompleter = null;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    completeSpeech();
  }
}
