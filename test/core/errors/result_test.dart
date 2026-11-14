import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/errors/failure.dart';
import 'package:ranjana_group/core/errors/result.dart';

void main() {
  test('Ok exposes value and maps', () {
    const Result<int> r = Ok(2);
    expect(r.isOk, isTrue);
    expect(r.getOrThrow(), 2);
    expect(r.map((v) => v * 10).getOrThrow(), 20);
  });

  test('Err propagates failure through map and throws on getOrThrow', () {
    const Result<int> r = Err(NotFoundFailure('missing'));
    expect(r.isOk, isFalse);
    final mapped = r.map((v) => v.toString());
    expect(mapped, isA<Err<String>>());
    expect(r.getOrThrow, throwsA(isA<NotFoundFailure>()));
  });
}
