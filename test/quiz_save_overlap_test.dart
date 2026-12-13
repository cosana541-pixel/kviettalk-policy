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

List<Word> _pool(String prefix) => List.generate(4, (i) => Word(
  id: '$prefix.$i',
  korean: '질문 $prefix $i',
  vietnamese: 'answer $prefix $i',
  koreanPronunciation: '',
  vietnamesePronunciation: '',
  category: 'fixture',
  imagePath: 'assets/images/drink/drink_001.png',
));

class _Words extends WordRepository {
  _Words(this.words);
  List<Word> words;

  @override
  Future<List<Word>> loadWords() async => words;
}

void main() {
  testWidgets('a pending wrong-answer save is tied to the answered round', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final oldWords = _pool('original');
    final repository = _Words(oldWords);
    final state = AppState(wordRepository: repository, favoriteService: FavoriteService());
    addTearDown(state.dispose);
    await state.initialize();
    await tester.pumpWidget(ChangeNotifierProvider<AppState>.value(
      value: state,
      child: const MaterialApp(home: Scaffold(
        body: QuizScreen(direction: LearningDirection.koreanToVietnamese),
      )),
    ));
    await tester.pumpAndSettle();
    final question = oldWords.singleWhere((word) => find.text(word.korean).evaluate().isNotEmpty);
    final wrong = oldWords.firstWhere((word) => word != question);
    final answer = tester.widget<ListTile>(find.widgetWithText(ListTile, wrong.vietnamese)).onTap!;
    final nextFinder = find.ancestor(
      of: find.text('Câu tiếp theo'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    await tester.ensureVisible(nextFinder);
    final next = tester.widget<FilledButton>(nextFinder).onPressed!;

    // A disjoint pool makes the next round deterministic with respect to IDs.
    repository.words = _pool('next');
    await state.initialize();
    answer();
    next();
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList(LearningStatsKeys.quizWrongIdsV2), [question.id]);
  });
}
