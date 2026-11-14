import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/widgets/stat_tile.dart';

void main() {
  test('short figures use large numerals, text values a smaller size', () {
    expect(StatTile.valueFontSize(null), 36);
    expect(StatTile.valueFontSize('1998'), 36);
    expect(StatTile.valueFontSize('India & International'), lessThan(36));
  });
}
