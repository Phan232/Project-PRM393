class CurrencyFormatter {
  // Format số tiền với dấu phẩy (VD: 1,000,000 VNĐ)
  // Hỗ trợ cả int và double (double sẽ được làm tròn)
  static String format(num amount) {
    // Chuyển num sang int (làm tròn nếu là double)
    int amountInt = amount.round();
    
    // Chuyển số thành string
    String amountStr = amountInt.toString();
    
    // Tách phần nguyên
    StringBuffer result = StringBuffer();
    int count = 0;
    
    // Duyệt từ phải sang trái
    for (int i = amountStr.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        result.write(',');
      }
      result.write(amountStr[i]);
      count++;
    }
    
    // Đảo ngược lại
    return '${result.toString().split('').reversed.join('')} VNĐ';
  }

  // Format số tiền không có "VNĐ" (VD: 1,000,000)
  // Hỗ trợ cả int và double (double sẽ được làm tròn)
  static String formatWithoutSymbol(num amount) {
    int amountInt = amount.round();
    String amountStr = amountInt.toString();
    StringBuffer result = StringBuffer();
    int count = 0;
    
    for (int i = amountStr.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        result.write(',');
      }
      result.write(amountStr[i]);
      count++;
    }
    
    return result.toString().split('').reversed.join('');
  }

  // Format với dấu chấm thay vì phẩy (VD: 1.000.000 VNĐ)
  // Hỗ trợ cả int và double (double sẽ được làm tròn)
  static String formatWithDot(num amount) {
    String formatted = formatWithoutSymbol(amount);
    return '${formatted.replaceAll(',', '.')} VNĐ';
  }
}
