import '../models/hangul_quiz_question.dart';

const hangulPalatalizationQuizQuestions = <HangulQuizQuestion>[
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'굳이' được phát âm đúng như thế nào?",
    options: ['구지', '구디', '구치', '굳이'],
    correctAnswer: '구지',
    explanation:
        'ㄷ gặp hậu tố 이 và biến thành [ㅈ]: [구지].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'같이' được phát âm đúng như thế nào?",
    options: ['가티', '가치', '가지', '같이'],
    correctAnswer: '가치',
    explanation:
        'ㅌ gặp hậu tố 이 và biến thành [ㅊ]: [가치].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'밭이' được phát âm đúng như thế nào?",
    options: ['바티', '바지', '바치', '밭이'],
    correctAnswer: '바치',
    explanation:
        'ㅌ gặp trợ từ 이 và biến thành [ㅊ]: [바치].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "'해돋이' được phát âm đúng như thế nào?",
    options: ['해도디', '해도치', '해돋이', '해도지'],
    correctAnswer: '해도지',
    explanation:
        'ㄷ đổi thành [ㅈ] trước hậu tố 이: [해도지].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        "'곧이듣다' được phát âm thế nào sau tất cả biến đổi?",
    options: ['고지듣따', '고디듣다', '고치듣따', '곧이듣다'],
    correctAnswer: '고지듣따',
    explanation:
        'ㄷ gặp hậu tố 이 đổi thành [ㅈ], sau đó ㄷ phía sau được căng hóa thành [ㄸ]: [고지듣따].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: "Biến đổi nào được áp dụng trong '땀받이'?",
    options: ['ㄷ → [ㅌ]', 'ㄷ → [ㅈ]', 'ㅌ → [ㅊ]', 'ㄷ → [ㄴ]'],
    correctAnswer: 'ㄷ → [ㅈ]',
    explanation:
        'ㄷ của 받 đổi thành [ㅈ] trước hậu tố 이, tạo cách đọc [땀바지].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        "Kết quả khi trợ từ 이 kết hợp sau ㄾ trong '벼훑이'?",
    options: ['벼훌티', '벼후리', '벼훌치', '벼훌지'],
    correctAnswer: '벼훌치',
    explanation:
        'ㄹ trong ㄾ vẫn là âm cuối, còn ㅌ đổi thành [ㅊ] trước trợ từ 이: [벼훌치].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: 'Điều kiện nào làm xảy ra biến âm vòm miệng?',
    options: [
      'Phụ âm cuối ㄱ + nguyên âm 아',
      'Phụ âm cuối ㅂ + phụ âm ㄴ',
      'Phụ âm cuối ㄴ + phụ âm ㄹ',
      'Phụ âm cuối ㄷ·ㅌ + 이 của trợ từ hoặc hậu tố',
    ],
    correctAnswer: 'Phụ âm cuối ㄷ·ㅌ + 이 của trợ từ hoặc hậu tố',
    explanation:
        'Khi phụ âm cuối ㄷ·ㅌ kết hợp với 이 của trợ từ hoặc hậu tố, chúng lần lượt đổi thành [ㅈ]·[ㅊ].',
  ),
];
