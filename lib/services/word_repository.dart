import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/word.dart';

// 로컬 JSON 파일을 읽는 전용 클래스입니다.
// 나중에 데이터 파일이 바뀌어도 화면 코드는 거의 수정하지 않아도 됩니다.
class WordRepository {
  Future<List<Word>> loadWords() async {
    final jsonString = await rootBundle.loadString('assets/data/words.json');
    return parseWords(jsonString);
  }

  List<Word> parseWords(String jsonString) {
    final decoded = jsonDecode(jsonString);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Word data must be a JSON array.');
    }

    final ids = <String>{};
    final words = <Word>[];

    for (var index = 0; index < decoded.length; index++) {
      final item = decoded[index];
      if (item is! Map<String, dynamic>) {
        throw FormatException('Word at index $index must be a JSON object.');
      }

      final id = item['id'];
      if (id is! String || id.trim().isEmpty) {
        throw FormatException(
          'Word at index $index is missing a non-empty string id.',
        );
      }
      if (!ids.add(id)) {
        throw FormatException('Duplicate word id "$id" at index $index.');
      }

      words.add(Word.fromJson(item));
    }

    return words;
  }
}
