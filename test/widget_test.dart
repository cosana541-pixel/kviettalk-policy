import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:korean_vietnamese_app/data/app_state.dart';
import 'package:korean_vietnamese_app/main.dart';
import 'package:korean_vietnamese_app/models/word.dart';
import 'package:korean_vietnamese_app/screens/quiz_screen.dart';
import 'package:korean_vietnamese_app/screens/writing_practice_screen.dart';
import 'package:korean_vietnamese_app/services/favorite_service.dart';
import 'package:korean_vietnamese_app/services/word_repository.dart';
import 'package:korean_vietnamese_app/utils/learning_direction.dart';
import 'package:korean_vietnamese_app/utils/learning_progress_tracker.dart';
import 'package:korean_vietnamese_app/utils/learning_stats_keys.dart';
import 'package:korean_vietnamese_app/utils/word_search.dart';

void main() {
  test('Word availability supports current and legacy image fields', () {
    const currentImageWord = Word(
      id: 'test.word.current-image',
      korean: '물',
      vietnamese: 'Nước',
      koreanPronunciation: '물',
      vietnamesePronunciation: '느억',
      category: '음료',
      imagePath: 'assets/images/drink/drink_001.png',
    );
    const legacyImageWord = Word(
      id: 'test.word.legacy-image',
      korean: '쌀국수',
      vietnamese: 'Phở',
      koreanPronunciation: '쌀국수',
      vietnamesePronunciation: '퍼',
      category: '음식',
      image: 'assets/images/words/pho.png',
    );
    const unavailableWord = Word(
      id: 'test.word.unavailable',
      korean: '숨김',
      vietnamese: 'Ẩn',
      koreanPronunciation: '숨김',
      vietnamesePronunciation: '언',
      category: '기타',
    );

    expect(currentImageWord.isAvailableForLearning, isTrue);
    expect(legacyImageWord.isAvailableForLearning, isTrue);
    expect(unavailableWord.isAvailableForLearning, isFalse);
  });

  test('Word supports legacy, two-category, and three-category data', () {
    final legacyWord = Word.fromJson(const <String, dynamic>{
      'id': 'test.word.legacy-category',
      'korean': '물',
      'vietnamese': 'Nước',
      'koreanPronunciation': '물',
      'vietnamesePronunciation': '느억',
      'category': '음료',
    });
    final twoCategoryWord = Word.fromJson(const <String, dynamic>{
      'id': 'test.word.two-category',
      'korean': '김치',
      'vietnamese': 'Kim chi',
      'koreanPronunciation': '김치',
      'vietnamesePronunciation': '',
      'category': '한국생활',
      'categories': <String>['음식', '한국생활'],
    });
    const threeCategoryWord = Word(
      id: 'test.word.three-category',
      korean: '엘리베이터',
      vietnamese: 'Thang máy',
      koreanPronunciation: '엘리베이터',
      vietnamesePronunciation: '',
      category: '호텔',
      categories: <String>['호텔', '한국생활', '회사'],
    );

    final emptyCategoriesWord = Word.fromJson(const <String, dynamic>{
      'id': 'test.word.empty-categories',
      'korean': '물',
      'vietnamese': 'Nước',
      'koreanPronunciation': '물',
      'vietnamesePronunciation': '느억',
      'category': '음료',
      'categories': <String>[],
    });
    final duplicateCategoriesWord = Word.fromJson(const <String, dynamic>{
      'id': 'test.word.duplicate-categories',
      'korean': '김치',
      'vietnamese': 'Kim chi',
      'koreanPronunciation': '김치',
      'vietnamesePronunciation': '',
      'category': '한국생활',
      'categories': <String>['음식', '한국생활', '음식'],
    });
    final missingLegacyCategoryWord = Word.fromJson(const <String, dynamic>{
      'id': 'test.word.missing-primary-category',
      'korean': '김치',
      'vietnamese': 'Kim chi',
      'koreanPronunciation': '김치',
      'vietnamesePronunciation': '',
      'category': '한국생활',
      'categories': <String>['음식', '여행'],
    });

    expect(legacyWord.categories, const <String>['음료']);
    expect(emptyCategoriesWord.categories, const <String>['음료']);
    expect(twoCategoryWord.categories, const <String>['음식', '한국생활']);
    expect(duplicateCategoriesWord.categories, const <String>['음식', '한국생활']);
    expect(missingLegacyCategoryWord.categories, const <String>[
      '한국생활',
      '음식',
      '여행',
    ]);
    expect(twoCategoryWord.belongsToCategory('음식'), isTrue);
    expect(twoCategoryWord.belongsToCategory('한국생활'), isTrue);
    expect(threeCategoryWord.categories, const <String>['호텔', '한국생활', '회사']);
    expect(threeCategoryWord.belongsToCategory('회사'), isTrue);
    expect(wordMatchesSearch(twoCategoryWord, '김치'), isTrue);
    expect(
      <Word>[twoCategoryWord].where((word) => wordMatchesSearch(word, '김치')),
      hasLength(1),
    );
  });

  test('word data exposes exactly the image-backed learning set', () async {
    final words = await WordRepository().loadWords();
    final availableWords = words
        .where((word) => word.isAvailableForLearning)
        .toList();
    final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assetPaths = assetManifest.listAssets().toSet();

    expect(words, hasLength(2066));
    expect(availableWords, hasLength(1251));
    expect(words.length - availableWords.length, 815);
    final multiCategoryWords = words
        .where((word) => word.categories.length > 1)
        .toList();
    expect(multiCategoryWords, hasLength(115));
    expect(
      multiCategoryWords.where((word) => word.categories.length == 2),
      hasLength(112),
    );
    expect(
      multiCategoryWords.where((word) => word.categories.length >= 3),
      hasLength(3),
    );

    final imageBackedLearningKeys = availableWords
        .map(
          (word) => <Object?>[
            word.korean,
            word.vietnamese,
            word.koreanPronunciation,
            word.vietnamesePronunciation,
            word.resolvedImagePath,
          ].join('\u001f'),
        )
        .toList();
    expect(
      imageBackedLearningKeys.toSet(),
      hasLength(imageBackedLearningKeys.length),
    );

    final kimchiWords = words.where((word) => word.korean == '김치').toList();
    expect(kimchiWords, hasLength(1));
    expect(kimchiWords.single.belongsToCategory('음식'), isTrue);
    expect(kimchiWords.single.belongsToCategory('한국생활'), isTrue);
    expect(
      words.where(
        (word) => word.belongsToCategory('음식') && word.korean == '김치',
      ),
      hasLength(1),
    );
    expect(
      words.where(
        (word) => word.belongsToCategory('한국생활') && word.korean == '김치',
      ),
      hasLength(1),
    );
    expect(
      words.where(
        (word) => word.korean == '김치' && wordMatchesSearch(word, '김치'),
      ),
      hasLength(1),
    );

    final elevatorWords = words
        .where((word) => word.korean == '엘리베이터')
        .toList();
    expect(elevatorWords, hasLength(1));
    expect(elevatorWords.single.categories, const <String>['호텔', '한국생활', '회사']);
    expect(
      availableWords.where(
        (word) => !assetPaths.contains(word.resolvedImagePath),
      ),
      isEmpty,
    );
    expect(
      availableWords.any(
        (word) => word.category == '음식' && word.korean == '쌀국수',
      ),
      isTrue,
    );
    expect(
      availableWords.any(
        (word) => word.category == '음식' && word.korean == '맛있어요',
      ),
      isTrue,
    );
  });

  test('AppState exposes every category of a multi-category word', () async {
    const multiCategoryWord = Word(
      id: 'test.word.multi-category',
      korean: '김치',
      vietnamese: 'Kim chi',
      koreanPronunciation: '김치',
      vietnamesePronunciation: '',
      category: '한국생활',
      categories: <String>['음식', '한국생활'],
      imagePath: 'assets/images/food/food_002.png',
    );
    final appState = AppState(
      wordRepository: _FakeWordRepository(words: const [multiCategoryWord]),
      favoriteService: _FakeFavoriteService(),
    );

    await appState.initialize();

    expect(appState.words, const <Word>[multiCategoryWord]);
    expect(appState.categories, const <String>['음식', '한국생활']);
  });

  test('AppState exposes only words available for learning', () async {
    const visibleWord = Word(
      id: 'test.word.visible',
      korean: '쌀국수',
      vietnamese: 'Phở',
      koreanPronunciation: '쌀국수',
      vietnamesePronunciation: '퍼',
      category: '음식',
      image: 'assets/images/words/pho.png',
    );
    const hiddenWord = Word(
      id: 'test.word.hidden',
      korean: '숨김',
      vietnamese: 'Ẩn',
      koreanPronunciation: '숨김',
      vietnamesePronunciation: '언',
      category: '빈 카테고리',
    );
    final appState = AppState(
      wordRepository: _FakeWordRepository(
        words: const [visibleWord, hiddenWord],
      ),
      favoriteService: _FakeFavoriteService(
        favoriteIds: {visibleWord.id, hiddenWord.id},
      ),
    );

    await appState.initialize();

    expect(appState.words, const [visibleWord]);
    expect(appState.categories, const ['음식']);
    expect(appState.favoriteWords, const [visibleWord]);
  });

  testWidgets('K-Viet Talk first screen smoke test', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const KVietTalkApp());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pump();

    expect(find.text('K-Viet Talk'), findsWidgets);
    expect(find.text('Ứng dụng học tiếng Hàn cho người Việt'), findsOneWidget);
    expect(find.text('Học hôm nay'), findsOneWidget);
    expect(find.text('Mục tiêu hôm nay 0/10'), findsOneWidget);
    expect(find.text('Bắt đầu chuỗi học tập hôm nay'), findsOneWidget);
    expect(find.text('Bắt đầu nhanh'), findsOneWidget);
    expect(find.text('Từ vựng'), findsWidgets);
    expect(find.text('Quiz'), findsWidgets);
  });

  testWidgets('Writing practice screen smoke test', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState(
      wordRepository: _FakeWordRepository(),
      favoriteService: _FakeFavoriteService(),
    );

    await tester.runAsync(() async {
      await appState.initialize();
    });
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: const MaterialApp(home: Scaffold(body: WritingPracticeScreen())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Luyện viết'), findsWidgets);
    expect(find.text('Tổng'), findsOneWidget);
    expect(find.text('Đúng'), findsOneWidget);
    expect(find.text('Sai'), findsOneWidget);
    expect(find.text('Tỷ lệ'), findsOneWidget);
    expect(find.text('Đặt lại thống kê'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Không có danh sách từ sai'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Không có danh sách từ sai'), findsOneWidget);
  });

  test('Learning progress tracker counts streak once per day', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final tracker = LearningProgressTracker(preferences);
    final today = DateTime(2026, 6, 12);

    await tracker.recordActivity(now: today);
    await tracker.recordActivity(now: today);

    expect(preferences.getInt(LearningStatsKeys.todayCount), 2);
    expect(preferences.getInt(LearningStatsKeys.streakCount), 1);
  });

  testWidgets('Quiz answer records learning activity', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState(
      wordRepository: _FakeWordRepository(
        words: const [
          Word(
            id: 'test.quiz.water',
            korean: '물',
            vietnamese: 'Nước',
            koreanPronunciation: '물',
            vietnamesePronunciation: '느억',
            category: '음식',
            imagePath: 'assets/images/words/water.png',
          ),
          Word(
            id: 'test.quiz.rice',
            korean: '밥',
            vietnamese: 'Cơm',
            koreanPronunciation: '밥',
            vietnamesePronunciation: '껌',
            category: '음식',
            imagePath: 'assets/images/words/rice.png',
          ),
          Word(
            id: 'test.quiz.coffee',
            korean: '커피',
            vietnamese: 'Cà phê',
            koreanPronunciation: '커피',
            vietnamesePronunciation: '까 페',
            category: '음식',
            imagePath: 'assets/images/words/coffee.png',
          ),
          Word(
            id: 'test.quiz.tea',
            korean: '차',
            vietnamese: 'Trà',
            koreanPronunciation: '차',
            vietnamesePronunciation: '짜',
            category: '음식',
            imagePath: 'assets/images/words/delicious.png',
          ),
        ],
      ),
      favoriteService: _FakeFavoriteService(),
    );

    await tester.runAsync(() async {
      await appState.initialize();
    });
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: const MaterialApp(
          home: Scaffold(
            body: QuizScreen(direction: LearningDirection.vietnameseToKorean),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Chọn đáp án đúng'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(4));

    await tester.tap(find.byType(ListTile).first);
    await tester.pump(const Duration(milliseconds: 300));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getInt(LearningStatsKeys.todayCount), 1);
    expect(preferences.getInt(LearningStatsKeys.streakCount), 1);
  });

  test(
    'Quiz rounds skip blank fields without mutating multi-category words',
    () {
      const blankQuestion = Word(
        id: 'test.quiz.blank',
        korean: '관제탑',
        vietnamese: '',
        koreanPronunciation: '관제탑',
        vietnamesePronunciation: '',
        category: '공항',
        categories: <String>['공항', '교통'],
        imagePath: 'assets/images/traffic/traffic_059.webp',
      );
      const kimchi = Word(
        id: 'test.quiz.kimchi',
        korean: '김치',
        vietnamese: 'Kim chi',
        koreanPronunciation: '김치',
        vietnamesePronunciation: '',
        category: '한국생활',
        categories: <String>['음식', '한국생활'],
        imagePath: 'assets/images/food/food_002.png',
      );
      const elevator = Word(
        id: 'test.quiz.elevator',
        korean: '엘리베이터',
        vietnamese: 'Thang máy',
        koreanPronunciation: '엘리베이터',
        vietnamesePronunciation: '',
        category: '호텔',
        categories: <String>['호텔', '한국생활', '회사'],
        imagePath: 'assets/images/hotel/hotel_018.png',
      );
      const hallway = Word(
        id: 'test.quiz.hallway',
        korean: '복도',
        vietnamese: 'Hành lang',
        koreanPronunciation: '복도',
        vietnamesePronunciation: '',
        category: '호텔',
        categories: <String>['호텔', '회사', '장소'],
        imagePath: 'assets/images/place/place_018.png',
      );
      const water = Word(
        id: 'test.quiz.water-option',
        korean: '물',
        vietnamese: 'Nước',
        koreanPronunciation: '물',
        vietnamesePronunciation: '',
        category: '음료',
        imagePath: 'assets/images/drink/drink_001.png',
      );
      const rice = Word(
        id: 'test.quiz.rice-option',
        korean: '밥',
        vietnamese: 'Cơm',
        koreanPronunciation: '밥',
        vietnamesePronunciation: '',
        category: '음식',
        imagePath: 'assets/images/food/food_001.png',
      );
      const sourceWords = <Word>[
        blankQuestion,
        kimchi,
        elevator,
        hallway,
        water,
        rice,
      ];
      final originalWords = List<Word>.of(sourceWords);
      final generator = QuizQuestionGenerator(random: _ZeroRandom());

      final twoCategoryRound = generator.createRound(
        sourceWords,
        LearningDirection.vietnameseToKorean,
      );
      expect(twoCategoryRound, isNotNull);
      expect(twoCategoryRound!.question, same(kimchi));

      final threeCategoryWords = <Word>[
        blankQuestion,
        elevator,
        hallway,
        water,
        rice,
        kimchi,
      ];
      final threeCategoryRound = generator.createRound(
        threeCategoryWords,
        LearningDirection.vietnameseToKorean,
      );
      expect(threeCategoryRound, isNotNull);
      expect(threeCategoryRound!.question, same(elevator));

      for (var index = 0; index < 20; index++) {
        final rotatedWords = <Word>[
          blankQuestion,
          ...sourceWords.skip(1 + (index % 5)),
          ...sourceWords.skip(1).take(index % 5),
        ];
        final round = generator.createRound(
          rotatedWords,
          LearningDirection.vietnameseToKorean,
        );

        expect(round, isNotNull);
        expect(
          round!.question.questionText(LearningDirection.vietnameseToKorean),
          isNot(isEmpty),
        );
        final answers = round.options
            .map(
              (word) => word.answerText(LearningDirection.vietnameseToKorean),
            )
            .toList();
        expect(answers, hasLength(4));
        expect(answers.every((answer) => answer.trim().isNotEmpty), isTrue);
        expect(answers.toSet(), hasLength(4));
        expect(round.options, isNot(contains(blankQuestion)));
      }

      expect(sourceWords, orderedEquals(originalWords));
    },
  );
}

class _ZeroRandom implements Random {
  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;
}

class _FakeWordRepository extends WordRepository {
  _FakeWordRepository({this.words = _defaultWords});

  final List<Word> words;

  static const List<Word> _defaultWords = [
    Word(
      id: 'test.word.default',
      korean: '안녕하세요',
      vietnamese: 'Xin chào',
      koreanPronunciation: '안녕하세요',
      vietnamesePronunciation: '씬 짜오',
      category: '인사',
      imagePath: 'assets/images/words/water.png',
    ),
  ];

  @override
  Future<List<Word>> loadWords() async {
    return words;
  }
}

class _FakeFavoriteService extends FavoriteService {
  _FakeFavoriteService({this.favoriteIds = const <String>{}});

  final Set<String> favoriteIds;

  @override
  Future<Set<String>> loadFavoriteIds() async {
    return Set<String>.of(favoriteIds);
  }

  @override
  Future<void> saveFavoriteIds(Set<String> ids) async {}
}
