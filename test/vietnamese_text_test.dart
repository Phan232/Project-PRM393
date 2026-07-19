import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';

void main() {
  test('normalizeForSearch folds Vietnamese accents and case', () {
    expect(VietnameseText.normalizeForSearch('Thuốc Đau Đầu'), 'thuoc dau dau');
    expect(VietnameseText.normalizeForSearch('  CẢM cúm  '), 'cam cum');
  });

  test('isComposing detects active IME composition', () {
    const value = TextEditingValue(
      text: 'thuo',
      composing: TextRange(start: 0, end: 4),
    );

    expect(VietnameseText.isComposing(value), isTrue);
    expect(VietnameseText.isComposing(const TextEditingValue(text: 'thuốc')), isFalse);
  });

  test('VietnameseTelexInputFormatter converts common Telex sequences', () {
    final formatter = VietnameseTelexInputFormatter();

    var value = const TextEditingValue(
      text: 'dd',
      selection: TextSelection.collapsed(offset: 2),
    );
    expect(formatter.formatEditUpdate(TextEditingValue.empty, value).text, 'đ');

    value = const TextEditingValue(
      text: 'tiee',
      selection: TextSelection.collapsed(offset: 4),
    );
    expect(formatter.formatEditUpdate(TextEditingValue.empty, value).text, 'tiê');

    value = const TextEditingValue(
      text: 'tiêngs',
      selection: TextSelection.collapsed(offset: 6),
    );
    expect(formatter.formatEditUpdate(TextEditingValue.empty, value).text, 'tiếng');
  });

  test('VietnameseTelexInputFormatter skips active IME composition', () {
    final formatter = VietnameseTelexInputFormatter();
    const value = TextEditingValue(
      text: 'aa',
      selection: TextSelection.collapsed(offset: 2),
      composing: TextRange(start: 0, end: 2),
    );

    expect(formatter.formatEditUpdate(TextEditingValue.empty, value), value);
  });
}
