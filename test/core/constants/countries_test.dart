import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/countries.dart';

String _sortKey(String name) => name
    .toLowerCase()
    .replaceAll('ô', 'o')
    .replaceAll('ã', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ü', 'u')
    .replaceAll('’', "'");

void main() {
  test('India is first', () {
    expect(Countries.all.first, Countries.india);
    expect(Countries.india.dialCode, '+91');
  });

  test('ISO codes are unique two-letter codes', () {
    final codes = Countries.all.map((c) => c.iso2).toList();
    expect(codes.toSet().length, codes.length);
    for (final c in codes) {
      expect(c, matches(RegExp(r'^[A-Z]{2}$')));
    }
  });

  test('dial codes are + followed by 1–3 digits', () {
    for (final c in Countries.all) {
      expect(c.dialCode, matches(RegExp(r'^\+\d{1,3}$')), reason: c.name);
    }
  });

  test('all countries after India are alphabetical', () {
    final rest = Countries.all.skip(1).map((c) => _sortKey(c.name)).toList();
    final sorted = [...rest]..sort();
    expect(rest, sorted);
  });

  test('covers major export markets with correct codes', () {
    expect(Countries.byIso2('ae')!.dialCode, '+971');
    expect(Countries.byIso2('US')!.dialCode, '+1');
    expect(Countries.byIso2('GB')!.dialCode, '+44');
    expect(Countries.byIso2('SA')!.dialCode, '+966');
    expect(Countries.byIso2('NG')!.dialCode, '+234');
    expect(Countries.byIso2('ZZ'), isNull);
    expect(Countries.all.length, greaterThan(190));
  });
}
