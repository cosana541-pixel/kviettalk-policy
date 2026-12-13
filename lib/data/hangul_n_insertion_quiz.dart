import '../models/hangul_quiz_question.dart';

const hangulNInsertionQuizQuestions = <HangulQuizQuestion>[
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Điều kiện cơ bản để có thể thêm âm ㄴ là gì?',
    options: [
      'Trong từ ghép hoặc từ phái sinh, phần trước kết thúc bằng phụ âm và phần sau bắt đầu bằng 이/야/여/요/유.',
      'Luôn áp dụng khi nguyên âm nhóm ㅣ đứng sau phụ âm cuối, bất kể ranh giới hình vị.',
      'Áp dụng trong từ ghép khi phần trước kết thúc bằng phụ âm và phần sau bắt đầu bằng mọi loại nguyên âm.',
      'Áp dụng trong từ ghép khi phần trước kết thúc bằng phụ âm và phần sau bắt đầu bằng ㄴ hoặc ㅁ.',
    ],
    correctAnswer:
        'Trong từ ghép hoặc từ phái sinh, phần trước kết thúc bằng phụ âm và phần sau bắt đầu bằng 이/야/여/요/유.',
    explanation:
        'Điều kiện cốt lõi là ranh giới hình vị: phần trước kết thúc bằng phụ âm và phần sau bắt đầu bằng 이/야/여/요/유.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt: 'Thứ tự biến đổi đúng của “꽃잎” là gì?',
    options: ['꽃잎 → 꽃입 → 꽃닙', '꽃잎 → 꽃닙 → 꼰닙', '꽃잎 → 꼰입 → 꼰닙', '꽃잎 → 꼳닙 → 꼰입'],
    correctAnswer: '꽃잎 → 꽃닙 → 꼰닙',
    explanation:
        'Trước hết thêm ㄴ để tạo [꽃닙], sau đó ㄷ cuối âm tiết bị mũi hóa thành ㄴ trước ㄴ, tạo [꼰닙].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Cặp dạng trung gian ngay sau khi thêm ㄴ và dạng cuối của “색연필” là gì?',
    options: [
      'Trung gian [색연필] · Cuối cùng [새견필]',
      'Trung gian [생년필] · Cuối cùng [색년필]',
      'Trung gian [색년필] · Cuối cùng [생년필]',
      'Trung gian [색녀필] · Cuối cùng [생녀필]',
    ],
    correctAnswer: 'Trung gian [색년필] · Cuối cùng [생년필]',
    explanation:
        'Dạng trung gian sau khi thêm ㄴ là [색년필]; sau khi ㄱ bị mũi hóa thành ㅇ, dạng cuối là [생년필].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Mô tả đúng biến đổi tiếp theo sau khi thêm ㄴ trong “내복약” là gì?',
    options: [
      'Sau khi thêm ㄴ, ㄴ đổi thành ㄹ, tạo [내볼략].',
      'Sau khi thêm ㄴ, ㅇ được nối âm, tạo [내보객].',
      'Sau khi thêm ㄴ, ㄱ được đọc căng thành ㄲ, tạo [내복깍].',
      'Sau khi thêm ㄴ tạo [내복냑], ㄱ bị mũi hóa thành ㅇ, tạo [내ː봉냑].',
    ],
    correctAnswer:
        'Sau khi thêm ㄴ tạo [내복냑], ㄱ bị mũi hóa thành ㅇ, tạo [내ː봉냑].',
    explanation:
        'Sau khi thêm ㄴ vào 내복+약, ㄱ cuối âm tiết đổi thành âm mũi ㅇ trước ㄴ mới.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Phát âm chuẩn của từ mới “직행열차” sau khi áp dụng thêm ㄴ và các biến đổi liên quan là gì?',
    options: ['지캥녈차', '직행녈차', '지캥열차', '직행년차'],
    correctAnswer: '지캥녈차',
    explanation:
        'Đây là ví dụ của Điều 29: ㄴ được thêm trước 열 và các biến đổi ở phần trước cũng được phản ánh, tạo [지캥녈차].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Vì sao không thể tự động thêm ㄴ chỉ vì thấy dạng phụ âm cuối + 이/야/여/요/유?',
    options: [
      'Vì quy tắc thêm ㄴ chỉ được phép trong từ Hán-Hàn.',
      'Vì cần kiểm tra đồng thời các điều kiện áp dụng, chẳng hạn có phải ranh giới hình vị của từ ghép hoặc từ phái sinh hay không.',
      'Vì luôn cấm thêm ㄴ khi phần sau là danh từ có thể dùng độc lập.',
      'Vì không thể thêm ㄴ sau khi quy phụ âm cuối về bảy âm đại diện.',
    ],
    correctAnswer:
        'Vì cần kiểm tra đồng thời các điều kiện áp dụng, chẳng hạn có phải ranh giới hình vị của từ ghép hoặc từ phái sinh hay không.',
    explanation:
        'Việc thêm ㄴ chủ yếu xảy ra ở ranh giới hình vị trong từ ghép hoặc từ phái sinh, vì vậy không thể chỉ nhìn hình thức chữ viết.',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Cặp quy tắc nào cùng được phản ánh trong “식용유 [시굥뉴]”?',
    options: [
      'Lưu âm hóa + căng hóa',
      'Biến âm vòm miệng + lược bỏ ㅎ',
      'Nối âm + thêm ㄴ',
      'Giản lược cụm phụ âm + bật hơi hóa',
    ],
    correctAnswer: 'Nối âm + thêm ㄴ',
    explanation:
        'ㄱ cuối của 식 nối sang nguyên âm sau, tạo [시굥]; sau đó ㄴ được thêm ở ranh giới 식용+유, tạo [시굥뉴].',
  ),
  HangulQuizQuestion(
    type: HangulQuizQuestionType.pronunciationGuide,
    prompt:
        'Ví dụ nào tiếp tục có biến âm mũi của phụ âm cuối sau khi thêm ㄴ?',
    options: ['솜이불 → 솜니불', '한여름 → 한녀름', '담요 → 담뇨', '꽃잎 → 꽃닙 → 꼰닙'],
    correctAnswer: '꽃잎 → 꽃닙 → 꼰닙',
    explanation:
        'Trong 꽃잎, sau khi thêm ㄴ tạo [꽃닙], ㄷ cuối âm tiết bị mũi hóa thành ㄴ, tạo [꼰닙].',
  ),
];
