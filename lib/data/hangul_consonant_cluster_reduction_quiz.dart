import '../models/hangul_quiz_question.dart';

const hangulConsonantClusterReductionQuizQuestions = <HangulQuizQuestion>[
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: '“넋” được phát âm thực tế như thế nào?',
    options: ['넉', '넋', '널', '넙'],
    correctAnswer: '넉',
    explanation:
        'ㄳ được phát âm thành [ㄱ] ở cuối âm tiết: [넉].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: '“앉다” được phát âm thực tế như thế nào?',
    options: ['안다', '안따', '앋따', '앉다'],
    correctAnswer: '안따',
    explanation:
        'Trong “앉다”, phụ âm cuối được phát âm là [ㄴ] và ㄷ ở đầu âm tiết sau được phát âm thành [ㄸ]. Vì vậy, cách đọc là [안따].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Sau khi giản lược ㄼ trong “여덟”, âm cuối nào còn lại?',
    options: ['[ㄱ]', '[ㅂ]', '[ㄹ]', '[ㄷ]'],
    correctAnswer: '[ㄹ]',
    explanation:
        'ㄼ trong 여덟 giữ lại [ㄹ] ở cuối âm tiết, tạo cách đọc [여덜].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: '“핥다” được phát âm thực tế như thế nào?',
    options: ['할다', '핟따', '핥다', '할따'],
    correctAnswer: '할따',
    explanation:
        'Trong “핥다”, phụ âm cuối được phát âm là [ㄹ] và ㄷ ở đầu âm tiết sau được phát âm thành [ㄸ]. Vì vậy, cách đọc là [할따].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Bước giản lược cụm phụ âm đầu tiên của “값” là gì?',
    options: ['ㅄ → [ㅂ]', 'ㅄ → [ㅅ]', 'ㅄ → [ㄱ]', 'ㅄ → [ㄷ]'],
    correctAnswer: 'ㅄ → [ㅂ]',
    explanation:
        'Cụm ㅄ được giản lược thành [ㅂ] ở cuối âm tiết, nên 값 được đọc là [갑].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Cách đọc nào phản ánh cả giản lược cụm phụ âm và căng hóa trong “읽다”?',
    options: ['일다', '익따', '일따', '익다'],
    correctAnswer: '익따',
    explanation:
        'ㄺ được giản lược thành [ㄱ] trước ㄷ, rồi ㄷ căng thành [ㄸ]: [익따].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: 'Thứ tự biến đổi đúng của “젊다” là gì?',
    options: [
      'ㄻ → [ㄹ] → [절따]',
      'ㄻ → [ㅂ] → [접따]',
      'ㄻ → [ㅁ] → [점따]',
      'ㄻ → [ㄴ] → [전따]',
    ],
    correctAnswer: 'ㄻ → [ㅁ] → [점따]',
    explanation:
        'ㄻ được giản lược thành [ㅁ], rồi ㄷ căng thành [ㄸ]: [점따].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: '“읊다” được phát âm thực tế như thế nào?',
    options: ['읍다', '을따', '읊다', '읍따'],
    correctAnswer: '읍따',
    explanation:
        'Sau ㄿ → [ㅂ], ㄷ tiếp tục được căng hóa thành [ㄸ]: [읍따].',
  ),
];
