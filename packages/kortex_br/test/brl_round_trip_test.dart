import 'package:test/test.dart';
import 'package:kortex_br/kortex_br.dart';

void main() {
  test('parseToCents treats values without decimal separator as reais', () {
    expect(BrlCurrencyFormatter.parseToCents('R\$ 5'), 500);
    expect(BrlCurrencyFormatter.parseToCents('5'), 500);
    expect(BrlCurrencyFormatter.parseToCents('-R\$ 1.234'), -123400);
    expect(BrlCurrencyFormatter.parseToCents('R\$ 5,5'), 550);
  });

  test('parseToCents(formatCents(n)) == n round-trip', () {
    for (final cents in [0, 1, 5, 50, 100, 550, 123456, -1, -500, -123456]) {
      final formatted = BrlCurrencyFormatter.formatCents(cents);
      expect(BrlCurrencyFormatter.parseToCents(formatted), cents);
    }
  });
}
