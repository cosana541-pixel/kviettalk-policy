import '../models/hangul_quiz_question.dart';

const hangulLiquidizationQuizQuestions = <HangulQuizQuestion>[
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'신라' được phát âm thực tế như thế nào?",
    options: ['실라', '신라', '심라', '신나'],
    correctAnswer: '실라',
    explanation: 'ㄴ + ㄹ đổi thành [ㄹㄹ]: [실라].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'난로' được phát âm thực tế như thế nào?",
    options: ['난로', '날ː로', '난노', '날노'],
    correctAnswer: '날ː로',
    explanation: 'ㄴ + ㄹ đổi thành [ㄹㄹ]: [날ː로].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'연락' được phát âm thực tế như thế nào?",
    options: ['연락', '연낙', '열락', '열낙'],
    correctAnswer: '열락',
    explanation: 'ㄴ + ㄹ đổi thành [ㄹㄹ]: [열락].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'신랑' được phát âm thực tế như thế nào?",
    options: ['신랑', '신낭', '실낭', '실랑'],
    correctAnswer: '실랑',
    explanation: 'ㄴ + ㄹ đổi thành [ㄹㄹ]: [실랑].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "Biến đổi nào được áp dụng trong '천리'?",
    options: ['ㄴ + ㄹ → [ㄹㄹ]', 'ㄴ + ㄹ → [ㄴㄴ]', 'ㄹ + ㄴ → [ㄹㄹ]', 'ㄴ + ㄹ → [ㄴㄹ]'],
    correctAnswer: 'ㄴ + ㄹ → [ㄹㄹ]',
    explanation:
        'Phụ âm cuối ㄴ đồng hóa với ㄹ phía sau, tạo cách đọc [철리].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'광한루' được phát âm đúng như thế nào?",
    options: ['광ː한루', '광ː할루', '광ː한누', '광ː할누'],
    correctAnswer: '광ː할루',
    explanation:
        'Phụ âm cuối ㄴ đổi thành [ㄹ] trước ㄹ: [광ː할루].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "Kết quả lưu âm hóa của '대관령' là gì?",
    options: ['대ː관령', '대ː관녕', '대ː괄령', '대ː괄녕'],
    correctAnswer: '대ː괄령',
    explanation:
        'Phụ âm cuối ㄴ đổi thành [ㄹ] trước ㄹ: [대ː괄령].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        "Cách đọc nào phản ánh cả lưu âm hóa và căng hóa trong '줄넘기'?",
    options: ['줄넘기', '준넘기', '줄럼기', '줄럼끼'],
    correctAnswer: '줄럼끼',
    explanation:
        'ㄹ + ㄴ đổi thành [ㄹㄹ], rồi ㄱ được căng hóa thành [ㄲ]: [줄럼끼].',
  ),
];
