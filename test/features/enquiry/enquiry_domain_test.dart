import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_validators.dart';

void main() {
  group('required', () {
    test('rejects null, empty and whitespace', () {
      for (final v in [null, '', '   ']) {
        expect(EnquiryValidators.required(v, 'x'), isNotNull);
      }
      expect(EnquiryValidators.required(' a ', 'x'), isNull);
    });
  });

  group('email', () {
    test('accepts valid business emails', () {
      for (final v in [
        'name@company.com',
        'first.last@sub.company.co.in',
        'sales+export@company-name.ae',
      ]) {
        expect(EnquiryValidators.email(v), isNull, reason: v);
      }
    });

    test('rejects invalid emails', () {
      for (final v in [
        '',
        'name',
        'name@',
        '@company.com',
        'a@b',
        'a b@c.com',
      ]) {
        expect(EnquiryValidators.email(v), isNotNull, reason: v);
      }
    });
  });

  group('contact number', () {
    test('accepts international and national formats', () {
      for (final v in [
        '+91 98765 43210',
        '+971-4-123-4567',
        '(022) 1234 5678',
        '9876543210',
        '+1 (415) 555-0100',
      ]) {
        expect(EnquiryValidators.contactNumber(v), isNull, reason: v);
      }
    });

    test('rejects empty, letters, misplaced + and wrong lengths', () {
      for (final v in [
        '',
        '   ',
        'call me',
        '98765abc',
        '91+98765',
        '123456',
        '1234567890123456',
      ]) {
        expect(EnquiryValidators.contactNumber(v), isNotNull, reason: v);
      }
    });
  });

  group('quantity', () {
    test('accepts positive numbers incl. decimals and thousands commas', () {
      expect(EnquiryValidators.quantity('500'), isNull);
      expect(EnquiryValidators.quantity('12.5'), isNull);
      expect(EnquiryValidators.quantity('1,000'), isNull);
      expect(EnquiryValidators.parseQuantity('1,000.5'), 1000.5);
    });

    test('rejects zero, negatives, text and absurd values', () {
      for (final v in ['', '0', '-5', 'abc', '1e12']) {
        expect(EnquiryValidators.quantity(v), isNotNull, reason: v);
      }
    });
  });

  test('maxLength', () {
    expect(EnquiryValidators.maxLength('abc', 3, 'X'), isNull);
    expect(EnquiryValidators.maxLength('abcd', 3, 'X'), isNotNull);
  });
}
