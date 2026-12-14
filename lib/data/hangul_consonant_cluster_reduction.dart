class HangulConsonantClusterReductionExample {
  const HangulConsonantClusterReductionExample({
    required this.writtenForm,
    required this.pronunciation,
    required this.cluster,
    required this.remainingFinal,
    required this.rule,
    required this.koreanExplanation,
    required this.vietnameseExplanation,
    this.chainRule,
  });

  final String writtenForm;
  final String pronunciation;
  final String cluster;
  final String remainingFinal;
  final String rule;
  final String koreanExplanation;
  final String vietnameseExplanation;
  final String? chainRule;

  bool get hasChainRule => chainRule != null;
}

const hangulConsonantClusterReductionExamples = <HangulConsonantClusterReductionExample>[
  HangulConsonantClusterReductionExample(
    writtenForm: '넋',
    pronunciation: '넉',
    cluster: 'ㄳ',
    remainingFinal: 'ㄱ',
    rule: 'ㄳ → [ㄱ]',
    koreanExplanation: '음절 끝의 겹받침 ㄳ은 표준 발음 [ㄱ]으로 소리 납니다.',
    vietnameseExplanation:
        'Ở cuối âm tiết, phụ âm cuối kép ㄳ được phát âm chuẩn thành [ㄱ].',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '앉다',
    pronunciation: '안따',
    cluster: 'ㄵ',
    remainingFinal: 'ㄴ',
    rule: 'ㄵ → [ㄴ]',
    chainRule: '된소리되기 · ㄷ → [ㄸ]',
    koreanExplanation:
        '‘앉다’는 받침 부분이 [ㄴ], 뒤의 ㄷ이 [ㄸ]으로 소리 나서 [안따]로 발음합니다.',
    vietnameseExplanation:
        'Trong “앉다”, phụ âm cuối được phát âm là [ㄴ] và ㄷ ở đầu âm tiết sau được phát âm thành [ㄸ]. Vì vậy, cách đọc là [안따].',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '여덟',
    pronunciation: '여덜',
    cluster: 'ㄼ',
    remainingFinal: 'ㄹ',
    rule: 'ㄼ → [ㄹ]',
    koreanExplanation: '음절 끝의 겹받침 ㄼ은 표준 발음 [ㄹ]로 소리 납니다.',
    vietnameseExplanation:
        'Ở cuối âm tiết, phụ âm cuối kép ㄼ được phát âm chuẩn thành [ㄹ].',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '핥다',
    pronunciation: '할따',
    cluster: 'ㄾ',
    remainingFinal: 'ㄹ',
    rule: 'ㄾ → [ㄹ]',
    chainRule: '된소리되기 · ㄷ → [ㄸ]',
    koreanExplanation:
        '‘핥다’는 받침 부분이 [ㄹ], 뒤의 ㄷ이 [ㄸ]으로 소리 나서 [할따]로 발음합니다.',
    vietnameseExplanation:
        'Trong “핥다”, phụ âm cuối được phát âm là [ㄹ] và ㄷ ở đầu âm tiết sau được phát âm thành [ㄸ]. Vì vậy, cách đọc là [할따].',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '값',
    pronunciation: '갑',
    cluster: 'ㅄ',
    remainingFinal: 'ㅂ',
    rule: 'ㅄ → [ㅂ]',
    koreanExplanation: '음절 끝의 겹받침 ㅄ은 표준 발음 [ㅂ]으로 소리 납니다.',
    vietnameseExplanation:
        'Ở cuối âm tiết, phụ âm cuối kép ㅄ được phát âm chuẩn thành [ㅂ].',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '닭',
    pronunciation: '닥',
    cluster: 'ㄺ',
    remainingFinal: 'ㄱ',
    rule: 'ㄺ → [ㄱ]',
    koreanExplanation: '음절 끝의 겹받침 ㄺ은 표준 발음 [ㄱ]으로 소리 납니다.',
    vietnameseExplanation:
        'Ở cuối âm tiết, phụ âm cuối kép ㄺ được phát âm chuẩn thành [ㄱ].',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '삶',
    pronunciation: '삼ː',
    cluster: 'ㄻ',
    remainingFinal: 'ㅁ',
    rule: 'ㄻ → [ㅁ]',
    koreanExplanation:
        '음절 끝의 겹받침 ㄻ은 표준 발음 [ㅁ]으로 소리 납니다. '
        '표준 발음의 장음은 [삼ː]으로 표시합니다.',
    vietnameseExplanation:
        'Ở cuối âm tiết, phụ âm cuối kép ㄻ được phát âm chuẩn thành [ㅁ]. Dấu ː biểu thị nguyên âm dài.',
  ),
  HangulConsonantClusterReductionExample(
    writtenForm: '읊다',
    pronunciation: '읍따',
    cluster: 'ㄿ',
    remainingFinal: 'ㅂ',
    rule: 'ㄿ → [ㅂ]: 읊다 → 읍다',
    chainRule: '된소리되기: 읍다 → 읍따',
    koreanExplanation:
        '먼저 겹받침 ㄿ이 [ㅂ]으로 단순화됩니다. '
        '그런 다음 뒤의 ㄷ이 된소리 [ㄸ]으로 바뀌어 [읍따]가 됩니다.',
    vietnameseExplanation:
        'Trước hết ㄿ được giản lược thành [ㅂ]. Sau đó ㄷ được căng hóa thành [ㄸ], tạo ra [읍따].',
  ),
];
