import 'package:flutter/services.dart';

class VietnameseText {
  VietnameseText._();

  static final List<MapEntry<RegExp, String>> _foldingRules = [
    MapEntry(
      RegExp('[\u00e0\u00e1\u1ea1\u1ea3\u00e3\u00e2\u1ea7\u1ea5\u1ead\u1ea9\u1eab\u0103\u1eb1\u1eaf\u1eb7\u1eb3\u1eb5]'),
      'a',
    ),
    MapEntry(
      RegExp('[\u00e8\u00e9\u1eb9\u1ebb\u1ebd\u00ea\u1ec1\u1ebf\u1ec7\u1ec3\u1ec5]'),
      'e',
    ),
    MapEntry(RegExp('[\u00ec\u00ed\u1ecb\u1ec9\u0129]'), 'i'),
    MapEntry(
      RegExp('[\u00f2\u00f3\u1ecd\u1ecf\u00f5\u00f4\u1ed3\u1ed1\u1ed9\u1ed5\u1ed7\u01a1\u1edd\u1edb\u1ee3\u1edf\u1ee1]'),
      'o',
    ),
    MapEntry(
      RegExp('[\u00f9\u00fa\u1ee5\u1ee7\u0169\u01b0\u1eeb\u1ee9\u1ef1\u1eed\u1eef]'),
      'u',
    ),
    MapEntry(RegExp('[\u1ef3\u00fd\u1ef5\u1ef7\u1ef9]'), 'y'),
    MapEntry(RegExp('[\u0111]'), 'd'),
    MapEntry(RegExp('[\u0300-\u036f]'), ''),
  ];

  static bool isComposing(TextEditingValue value) {
    return value.composing.isValid && !value.composing.isCollapsed;
  }

  static List<TextInputFormatter>? inputFormattersFor({
    TextInputType? keyboardType,
    bool readOnly = false,
    bool obscureText = false,
  }) {
    if (readOnly || obscureText) {
      return null;
    }

    if (keyboardType == null ||
        keyboardType == TextInputType.text ||
        keyboardType == TextInputType.multiline ||
        keyboardType == TextInputType.name ||
        keyboardType == TextInputType.streetAddress) {
      return [VietnameseTelexInputFormatter()];
    }

    return null;
  }

  static String normalizeForSearch(Object? value) {
    var normalized = (value ?? '').toString().trim().toLowerCase();
    for (final rule in _foldingRules) {
      normalized = normalized.replaceAll(rule.key, rule.value);
    }
    return normalized;
  }
}

class VietnameseTelexInputFormatter extends TextInputFormatter {
  VietnameseTelexInputFormatter();

  static final _letters = RegExp(r'[A-Za-zÀ-ỹà-ỹĐđ]');
  static const _toneKeys = {'s', 'f', 'r', 'x', 'j', 'z'};
  static const _toneIndex = {'z': 0, 'f': 1, 's': 2, 'r': 3, 'x': 4, 'j': 5};

  static const _toneTable = <String, List<String>>{
    'a': ['a', 'à', 'á', 'ả', 'ã', 'ạ'],
    'ă': ['ă', 'ằ', 'ắ', 'ẳ', 'ẵ', 'ặ'],
    'â': ['â', 'ầ', 'ấ', 'ẩ', 'ẫ', 'ậ'],
    'e': ['e', 'è', 'é', 'ẻ', 'ẽ', 'ẹ'],
    'ê': ['ê', 'ề', 'ế', 'ể', 'ễ', 'ệ'],
    'i': ['i', 'ì', 'í', 'ỉ', 'ĩ', 'ị'],
    'o': ['o', 'ò', 'ó', 'ỏ', 'õ', 'ọ'],
    'ô': ['ô', 'ồ', 'ố', 'ổ', 'ỗ', 'ộ'],
    'ơ': ['ơ', 'ờ', 'ớ', 'ở', 'ỡ', 'ợ'],
    'u': ['u', 'ù', 'ú', 'ủ', 'ũ', 'ụ'],
    'ư': ['ư', 'ừ', 'ứ', 'ử', 'ữ', 'ự'],
    'y': ['y', 'ỳ', 'ý', 'ỷ', 'ỹ', 'ỵ'],
  };

  static final _baseByChar = <String, String>{
    for (final entry in _toneTable.entries)
      for (final char in entry.value) char: entry.key,
  };

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (VietnameseText.isComposing(newValue)) {
      return newValue;
    }

    final selection = newValue.selection;
    if (!selection.isCollapsed || selection.baseOffset <= 0) {
      return newValue;
    }

    final converted = _convertAtCursor(newValue.text, selection.baseOffset);
    if (converted == null) {
      return newValue;
    }

    return TextEditingValue(
      text: converted.text,
      selection: TextSelection.collapsed(offset: converted.cursor),
    );
  }

  _ConvertedText? _convertAtCursor(String text, int cursor) {
    final trigger = text[cursor - 1].toLowerCase();

    final marked = _convertVowelMark(text, cursor, trigger);
    if (marked != null) {
      return marked;
    }

    if (_toneKeys.contains(trigger)) {
      return _convertTone(text, cursor, trigger);
    }

    return null;
  }

  _ConvertedText? _convertVowelMark(String text, int cursor, String trigger) {
    if (cursor < 2) {
      return null;
    }

    final previous = text[cursor - 2];
    final lowerPrevious = previous.toLowerCase();
    String? replacement;

    if (trigger == 'd' && lowerPrevious == 'd') {
      replacement = _matchCase(previous, 'đ');
    } else if (trigger == 'a' && lowerPrevious == 'a') {
      replacement = _matchCase(previous, 'â');
    } else if (trigger == 'w' && lowerPrevious == 'a') {
      replacement = _matchCase(previous, 'ă');
    } else if (trigger == 'e' && lowerPrevious == 'e') {
      replacement = _matchCase(previous, 'ê');
    } else if (trigger == 'o' && lowerPrevious == 'o') {
      replacement = _matchCase(previous, 'ô');
    } else if (trigger == 'w' && lowerPrevious == 'o') {
      replacement = _matchCase(previous, 'ơ');
    } else if (trigger == 'w' && lowerPrevious == 'u') {
      replacement = _matchCase(previous, 'ư');
    }

    if (replacement == null) {
      return null;
    }

    final converted = text.replaceRange(cursor - 2, cursor, replacement);
    return _ConvertedText(converted, cursor - 1);
  }

  _ConvertedText? _convertTone(String text, int cursor, String toneKey) {
    final syllableEnd = cursor - 1;
    var syllableStart = syllableEnd;
    while (syllableStart > 0 && _letters.hasMatch(text[syllableStart - 1])) {
      syllableStart--;
    }

    final syllable = text.substring(syllableStart, syllableEnd);
    final vowelOffset = _findToneVowelOffset(syllable);
    if (vowelOffset == null) {
      return null;
    }

    final vowelIndex = syllableStart + vowelOffset;
    final original = text[vowelIndex];
    final base = _baseByChar[original.toLowerCase()];
    final tone = _toneIndex[toneKey];
    if (base == null || tone == null) {
      return null;
    }

    final replacement = _matchCase(original, _toneTable[base]![tone]);
    final withoutToneKey = text.replaceRange(cursor - 1, cursor, '');
    final converted = withoutToneKey.replaceRange(
      vowelIndex,
      vowelIndex + 1,
      replacement,
    );

    return _ConvertedText(converted, cursor - 1);
  }

  int? _findToneVowelOffset(String syllable) {
    final vowelOffsets = <int>[];
    for (var i = 0; i < syllable.length; i++) {
      if (_baseByChar.containsKey(syllable[i].toLowerCase())) {
        vowelOffsets.add(i);
      }
    }
    if (vowelOffsets.isEmpty) {
      return null;
    }

    for (final offset in vowelOffsets) {
      final base = _baseByChar[syllable[offset].toLowerCase()];
      if (base == 'ă' || base == 'â' || base == 'ê' || base == 'ô' ||
          base == 'ơ' || base == 'ư') {
        return offset;
      }
    }

    if (vowelOffsets.length >= 2 && vowelOffsets.last == syllable.length - 1) {
      return vowelOffsets[vowelOffsets.length - 2];
    }
    return vowelOffsets.last;
  }

  String _matchCase(String original, String replacement) {
    return original == original.toUpperCase()
        ? replacement.toUpperCase()
        : replacement;
  }
}

class _ConvertedText {
  const _ConvertedText(this.text, this.cursor);

  final String text;
  final int cursor;
}
