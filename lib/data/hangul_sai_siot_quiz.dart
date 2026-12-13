import '../models/hangul_quiz_question.dart';

const hangulSaiSiotQuizQuestions = <HangulQuizQuestion>[
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Các bước tạo cách phát âm chính của “찻집” là gì?',
    options: [
      'Không đọc riêng 사이시옷; đổi ㅈ phía sau thành ㅉ và đọc là [차찝].',
      'Đổi 사이시옷 thành [ㄴ], rồi đọc là [찬집].',
      'Chỉ đọc 사이시옷 thành [ㄷ], giữ nguyên ㅈ phía sau và đọc là [찯집].',
      'Đổi ㅈ phía sau thành ㅊ và đọc là [차칩].',
    ],
    correctAnswer:
        'Không đọc riêng 사이시옷; đổi ㅈ phía sau thành ㅉ và đọc là [차찝].',
    explanation:
        'Theo khoản 1 Điều 30, không đọc riêng 사이시옷; chỉ đọc căng ㅈ phía sau thành ㅉ.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Phân biệt đúng cách đọc chính và cách đọc được chấp nhận của “냇가”?',
    options: [
      'Nguyên tắc [낻ː까] · Được chấp nhận [내ː까]',
      'Nguyên tắc [내ː까] · Được chấp nhận [낻ː까]',
      'Nguyên tắc [내ː가] · Được chấp nhận [낻ː가]',
      'Nguyên tắc [냇ː까] · Được chấp nhận [내ː가]',
    ],
    correctAnswer: 'Nguyên tắc [내ː까] · Được chấp nhận [낻ː까]',
    explanation:
        '[내ː까], chỉ đọc căng ㄱ thành ㄲ, là cách chính; [낻ː까] với 사이시옷 đọc thành [ㄷ] cũng được chấp nhận.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: 'Mô tả đúng về khoản 1?',
    options: [
      'Luôn đọc 사이시옷 thành [ㅅ]',
      'Luôn thêm âm [ㄴㄴ]',
      'Chỉ đọc căng phụ âm phía sau',
      'Đọc phụ âm phía sau thành âm bật hơi',
    ],
    correctAnswer: 'Chỉ đọc căng phụ âm phía sau',
    explanation:
        'Không đọc riêng 사이시옷; cách chính là đọc căng phụ âm đứng sau.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: 'Ví dụ nào có [ㄴㄴ] trước âm 이?',
    options: ['콧등 → 코뜽', '콧날 → 콘날', '뱃길 → 배낄', '나뭇잎 → 나문닙'],
    correctAnswer: '나뭇잎 → 나문닙',
    explanation:
        '나뭇잎 thuộc khoản 3, trong đó xuất hiện cách đọc [ㄴㄴ].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: '“깻잎” thuộc kiểu quy tắc nào?',
    options: [
      'Khoản 3 Điều 30: [ㄴㄴ] trước 이',
      'Nối âm',
      'Khoản 1 Điều 30: đọc căng',
      'Khoản 2 Điều 30: [ㄴ] trước ㄴ/ㅁ',
    ],
    correctAnswer: 'Khoản 3 Điều 30: [ㄴㄴ] trước 이',
    explanation:
        '깻잎 [깬닙] là trường hợp phát âm [ㄴㄴ] trước âm 이.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Ví dụ nào đọc 사이시옷 thành [ㄴ] trước ㄴ/ㅁ?',
    options: ['햇볕 → 해뼏', '콧날 → 콘날', '찻집 → 차찝', '깻잎 → 깬닙'],
    correctAnswer: '콧날 → 콘날',
    explanation:
        '콧날 thuộc khoản 2 và được phát âm [콘날].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Mô tả nào áp dụng sai quy tắc phát âm 사이시옷?',
    options: [
      'Cách đọc chính của 찻집 là [차찝], chỉ đọc căng ㅈ phía sau.',
      '콧날 được đọc là [콘날] vì ㄴ đứng sau 사이시옷.',
      '깻잎 thuộc kiểu đọc căng của khoản 1 nên chỉ đọc mạnh phụ âm phía sau.',
      '나뭇잎 được đọc là [나문닙] vì xuất hiện [ㄴㄴ] trước âm 이.',
    ],
    correctAnswer:
        '깻잎 thuộc kiểu đọc căng của khoản 1 nên chỉ đọc mạnh phụ âm phía sau.',
    explanation:
        '깻잎 thuộc khoản 3, kiểu [ㄴㄴ] trước âm 이, và được phát âm [깬닙] qua bước [깯닙].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Cặp cách đọc chính và cách được chấp nhận nào đúng?',
    options: [
      '콧등: Nguyên tắc [콛뜽] · Được chấp nhận [코뜽]',
      '깻잎: Nguyên tắc [깬닙] · Được chấp nhận [깯닙]',
      '콧날: Nguyên tắc [콘날] · Được chấp nhận [콛날]',
      '뱃길: Nguyên tắc [배낄] · Được chấp nhận [밷낄]',
    ],
    correctAnswer: '뱃길: Nguyên tắc [배낄] · Được chấp nhận [밷낄]',
    explanation:
        '[배낄] là cách chính và [밷낄] là cách được chấp nhận.',
  ),
];
