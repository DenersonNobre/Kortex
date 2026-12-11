import 'package:flutter_test/flutter_test.dart';
import 'package:kortex_core/kortex_core.dart';

void main() {
  test('WriteResult carries affectedCount and optional payload', () {
    const updated = WriteResult(affectedCount: 1, payload: {'id': '1'});
    expect(updated.affectedCount, 1);
    expect(updated.payload, {'id': '1'});

    const empty = WriteResult.none();
    expect(empty.affectedCount, 0);
    expect(empty.payload, isNull);
  });
}
