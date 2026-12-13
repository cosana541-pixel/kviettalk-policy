import '../models/hangul_quiz_question.dart';

const hangulHChangesQuizQuestions = <HangulQuizQuestion>[
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'놓고' được phát âm thực tế như thế nào?",
    options: ['노코', '놓고', '노고', '노토'],
    correctAnswer: '노코',
    explanation: 'ㅎ + ㄱ kết hợp thành [ㅋ]: [노코].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'좋던' được phát âm thực tế như thế nào?",
    options: ['좋던', '조ː턴', '조ː던', '조ː컨'],
    correctAnswer: '조ː턴',
    explanation: 'ㅎ + ㄷ kết hợp thành [ㅌ]: [조ː턴].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'쌓지' được phát âm thực tế như thế nào?",
    options: ['쌓지', '싸지', '싸치', '싿찌'],
    correctAnswer: '싸치',
    explanation: 'ㅎ + ㅈ kết hợp thành [ㅊ]: [싸치].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'먹히다' được phát âm thực tế như thế nào?",
    options: ['먹히다', '머기다', '머티다', '머키다'],
    correctAnswer: '머키다',
    explanation: 'ㄱ + ㅎ kết hợp thành [ㅋ]: [머키다].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'각하' được phát âm đúng như thế nào?",
    options: ['가카', '각하', '가가', '가타'],
    correctAnswer: '가카',
    explanation:
        'Phụ âm cuối ㄱ kết hợp với ㅎ phía sau thành âm bật hơi [ㅋ]: [가카].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'맏형' được phát âm đúng như thế nào?",
    options: ['마딩', '마텽', '마형', '맏형'],
    correctAnswer: '마텽',
    explanation:
        'Phụ âm cuối ㄷ kết hợp với ㅎ thành [ㅌ] và chuyển sang đầu âm tiết sau: [마텽].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "Kết quả khi ㄶ kết hợp với ㄱ trong '많고'?",
    options: ['만ː고', '맏ː꼬', '만ː코', '많고'],
    correctAnswer: '만ː코',
    explanation:
        'ㅎ trong ㄶ kết hợp với ㄱ thành [ㅋ], còn ㄴ vẫn là âm cuối: [만ː코].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Phụ âm cuối ㅂ kết hợp với ㅎ phía sau thành âm nào?',
    options: ['[ㅋ]', '[ㅌ]', '[ㅊ]', '[ㅍ]'],
    correctAnswer: '[ㅍ]',
    explanation:
        'Phụ âm cuối ㅂ kết hợp với ㅎ và được phát âm thành âm bật hơi [ㅍ].',
  ),
];
