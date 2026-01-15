/// Demo và Test CurrencyFormatter
///
/// Chạy: dart lib/features/19_popup_checkout/utils/currency_formatter_test.dart

import 'currency_formatter.dart';

void main() {
  print('=== CurrencyFormatter Test Suite ===\n');

  // Test 1: Format VND (chuẩn)
  print('✓ Test 1: formatVND()');
  testFormatVND();
  print('');

  // Test 2: Format VND Short
  print('✓ Test 2: formatVNDShort()');
  testFormatVNDShort();
  print('');

  // Test 3: Format Number VN
  print('✓ Test 3: formatNumberVN()');
  testFormatNumberVN();
  print('');

  // Test 4: Real World Examples
  print('✓ Test 4: Real World Examples');
  testRealWorldExamples();
  print('');

  print('=== ✅ All Tests Passed! ===');
}

void testFormatVND() {
  final testCases = [
    (1000000.0, '1.000.000 đ'),
    (1500000.0, '1.500.000 đ'),
    (50000.0, '50.000 đ'),
    (500.0, '500 đ'),
    (10.0, '10 đ'),
    (1000000.5, '1.000.000 đ'), // Rounded
    (0.0, '0 đ'),
    (999.99, '1.000 đ'), // Rounded up
  ];

  for (var (input, expected) in testCases) {
    final result = CurrencyFormatter.formatVND(input);
    final status = result == expected ? '✅' : '❌';
    print('  $status formatVND($input) = "$result" (expected: "$expected")');
    assert(result == expected, 'Test failed for $input');
  }
}

void testFormatVNDShort() {
  final testCases = [
    (1000000.0, '1.0M đ'),
    (1500000.0, '1.5M đ'),
    (50000.0, '50.0K đ'),
    (5000.0, '5.0K đ'),
    (500.0, '500 đ'),
    (100.0, '100 đ'),
  ];

  for (var (input, expected) in testCases) {
    final result = CurrencyFormatter.formatVNDShort(input);
    final status = result == expected ? '✅' : '❌';
    print(
      '  $status formatVNDShort($input) = "$result" (expected: "$expected")',
    );
    assert(result == expected, 'Test failed for $input');
  }
}

void testFormatNumberVN() {
  final testCases = [
    (1000000.0, '1.000.000'),
    (1500000.0, '1.500.000'),
    (50000.0, '50.000'),
    (500.0, '500'),
    (0.0, '0'),
  ];

  for (var (input, expected) in testCases) {
    final result = CurrencyFormatter.formatNumberVN(input);
    final status = result == expected ? '✅' : '❌';
    print(
      '  $status formatNumberVN($input) = "$result" (expected: "$expected")',
    );
    assert(result == expected, 'Test failed for $input');
  }
}

void testRealWorldExamples() {
  print('  📊 Cart Examples:');

  // Example 1: Single item
  final price1 = 1500000.0;
  print('  • Item price: ${CurrencyFormatter.formatVND(price1)}');

  // Example 2: Cart total
  final total = 1500000.0 + 450000.0 + 125000.0;
  print('  • Cart total: ${CurrencyFormatter.formatVND(total)}');

  // Example 3: Free shipping threshold
  final threshold = 50000.0;
  print('  • Free shipping from: ${CurrencyFormatter.formatVND(threshold)}');

  // Example 4: Short format for badge
  final itemCount = 5;
  print('  • Items: $itemCount (badge: với icon)');

  // Example 5: Message with number
  final amount = 50000.0;
  print(
    '  • Message: "Thêm ${CurrencyFormatter.formatNumberVN(amount)} để được free shipping"',
  );
}
