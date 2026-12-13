import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_state.dart';
import '../models/word.dart';
import '../utils/learning_direction.dart';
import '../utils/learning_progress_tracker.dart';
import '../utils/review_repository.dart';

class QuizRound {
  const QuizRound({required this.question, required this.options});

  final Word question;
  final List<Word> options;
}

class QuizQuestionGenerator {
  QuizQuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  QuizRound? createRound(List<Word> words, LearningDirection direction) {
    final candidates = words
        .where(
          (word) =>
              word.questionText(direction).trim().isNotEmpty &&
              word.answerText(direction).trim().isNotEmpty,
        )
        .toList();
    final uniqueAnswers = candidates
        .map((word) => word.answerText(direction).trim())
        .toSet();
    if (uniqueAnswers.length < 4) {
      return null;
    }

    final question = candidates[_random.nextInt(candidates.length)];
    final wrongOptions = _wrongOptionsFor(question, candidates, direction);
    final options = <Word>[question, ...wrongOptions.take(3)]..shuffle(_random);

    return QuizRound(
      question: question,
      options: List<Word>.unmodifiable(options),
    );
  }

  List<Word> _wrongOptionsFor(
    Word question,
    List<Word> candidates,
    LearningDirection direction,
  ) {
    final selectedAnswers = <String>{question.answerText(direction).trim()};
    final categoryOptions =
        candidates
            .where(
              (word) =>
                  word.id != question.id &&
                  word.categories.any(question.belongsToCategory),
            )
            .toList()
          ..shuffle(_random);
    final allOptions =
        candidates.where((word) => word.id != question.id).toList()
          ..shuffle(_random);
    final wrongOptions = <Word>[];

    void addOption(Word word) {
      if (selectedAnswers.add(word.answerText(direction).trim())) {
        wrongOptions.add(word);
      }
    }

    for (final word in categoryOptions) {
      if (wrongOptions.length == 3) {
        return wrongOptions;
      }
      addOption(word);
    }

    for (final word in allOptions) {
      if (wrongOptions.length == 3) {
        return wrongOptions;
      }
      addOption(word);
    }

    return wrongOptions;
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.direction, this.onQuizAnswered});

  final LearningDirection direction;
  final VoidCallback? onQuizAnswered;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final QuizQuestionGenerator _questionGenerator = QuizQuestionGenerator();

  Word? _question;
  List<Word> _options = <Word>[];
  Word? _selectedAnswer;
  bool _hasEnoughQuestions = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_question == null) {
      _makeQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = context.watch<AppState>().words;

    if (words.length < 4 || !_hasEnoughQuestions) {
      return const _EmptyState(
        icon: Icons.quiz_outlined,
        message: 'Không đủ từ để tạo câu đố.',
      );
    }

    final question = _question;
    if (question == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final isAnswered = _selectedAnswer != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Câu hỏi', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(
                  'Chọn đáp án đúng',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  question.questionText(widget.direction),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Từ này trong tiếng Hàn là gì?',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ..._options.map((option) {
          final isSelected = _selectedAnswer?.id == option.id;
          final isCorrect = question.id == option.id;

          Color? tileColor;
          if (isAnswered && isCorrect) {
            tileColor = Colors.green.shade100;
          } else if (isAnswered && isSelected && !isCorrect) {
            tileColor = Colors.red.shade100;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: tileColor,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              title: Text(
                option.answerText(widget.direction),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: isAnswered && isCorrect
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: isAnswered ? null : () => _selectAnswer(option),
            ),
          );
        }),
        const SizedBox(height: 16),
        if (isAnswered)
          Text(
            _selectedAnswer?.id == question.id
                ? 'Chính xác!'
                : 'Tiếc quá. Hãy thử lại.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          icon: const Icon(Icons.refresh),
          label: const Text('Câu tiếp theo'),
          onPressed: _makeQuestion,
        ),
      ],
    );
  }

  void _makeQuestion() {
    final words = context.read<AppState>().words;
    final round = _questionGenerator.createRound(words, widget.direction);

    setState(() {
      _hasEnoughQuestions = round != null;
      _question = round?.question;
      _options = round?.options ?? <Word>[];
      _selectedAnswer = null;
    });
  }

  Future<void> _selectAnswer(Word option) async {
    final question = _question;
    if (question == null || _selectedAnswer != null) {
      return;
    }

    final isCorrect = option.id == question.id;
    setState(() => _selectedAnswer = option);

    final preferences = await SharedPreferences.getInstance();
    await LearningProgressTracker(preferences).recordActivity();
    final reviewRepository = ReviewRepository(preferences);
    if (isCorrect) {
      await reviewRepository.removeWrongQuizWord(question);
    } else {
      await reviewRepository.addWrongQuizWord(question);
    }
    widget.onQuizAnswered?.call();
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
