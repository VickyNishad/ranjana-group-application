import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/countries.dart';
import 'package:ranjana_group/core/errors/result.dart';
import 'package:ranjana_group/features/enquiry/data/mock_enquiry_repository.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry.dart';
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

  group('mobile', () {
    test('accepts national numbers with separators', () {
      for (final v in ['9876543210', '98765 43210', '(022) 1234-5678']) {
        expect(EnquiryValidators.mobile(v), isNull, reason: v);
      }
    });

    test('rejects letters, too short and too long', () {
      expect(EnquiryValidators.mobile('98765abc'), isNotNull);
      expect(EnquiryValidators.mobile('12345'), isNotNull);
      expect(EnquiryValidators.mobile('123456789012345'), isNotNull);
      expect(EnquiryValidators.mobile(''), isNotNull);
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

  test('international mobile combines dial code and number', () {
    const e = Enquiry(
      contactPerson: 'A',
      companyName: 'B',
      email: 'a@b.co',
      country: Countries.india,
      mobile: ' 98765 43210 ',
      quantity: 1,
      unit: 'Litres',
      deliveryLocation: 'Mumbai',
    );
    expect(e.internationalMobile, '+91 98765 43210');
  });

  test('mock repository never claims delivery', () async {
    const e = Enquiry(
      contactPerson: 'A',
      companyName: 'B',
      email: 'a@b.co',
      country: Countries.india,
      mobile: '9876543210',
      quantity: 1,
      unit: 'Litres',
      deliveryLocation: 'Mumbai',
    );
    final result = await const MockEnquiryRepository().submit(e);
    expect((result as Ok<EnquirySubmission>).value.delivered, isFalse);
    expect(result.value.reference, isNull);
  });
}
