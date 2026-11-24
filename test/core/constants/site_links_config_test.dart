import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/constants/social_links.dart';
import 'package:ranjana_group/core/constants/whatsapp_config.dart';

// Test-only numbers (never shipped): reserved/fictional ranges.
const _validIntl = '+1 (555) 010-0123';
const _validDigits = '15550100123';

void main() {
  group('configuration has no invented business data', () {
    test('WhatsApp number comes from CompanyInfo (supplied number)', () {
      expect(WhatsAppConfig.number, CompanyInfo.whatsappNumber);
      expect(WhatsAppConfig.number, '917897789731');
    });

    test('all four platforms are configured, with no URLs yet', () {
      expect(
        SocialMediaConfig.links.map((l) => l.platform),
        SocialPlatform.values,
      );
      for (final l in SocialMediaConfig.links) {
        expect(l.url, isNull, reason: l.platform.label);
        expect(l.isVerified, isFalse);
      }
    });

    test('default message is the approved text', () {
      expect(
        WhatsAppConfig.defaultMessage,
        'Hello Ranjana Group, I would like to enquire about your products.',
      );
    });
  });

  group('WhatsApp number validation', () {
    test('accepts international formats and normalises to digits', () {
      expect(WhatsAppConfig.normalise(_validIntl), _validDigits);
      expect(WhatsAppConfig.normalise('+44 20 7946 0958'), '442079460958');
      expect(WhatsAppConfig.normalise('15550100123'), _validDigits);
    });

    test('rejects missing, national, malformed and dummy numbers', () {
      for (final v in <String?>[
        null,
        '',
        '   ',
        '09876543210', // national format, no country code
        '1234567', // too short
        '1234567890123456', // too long (> 15)
        '91+9876543210', // misplaced +
        'abc5550100123',
        '0000000000',
        '9999999999',
      ]) {
        expect(WhatsAppConfig.normalise(v), isNull, reason: '$v');
      }
    });
  });

  group('WhatsApp click-to-chat URL', () {
    test('official wa.me format with encoded default message', () {
      final uri = WhatsAppConfig.chatUri(_validIntl)!;
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/$_validDigits');
      expect(uri.queryParameters['text'], WhatsAppConfig.defaultMessage);
      expect(uri.toString(), startsWith('https://wa.me/$_validDigits?text='));
      expect(uri.toString(), isNot(contains(' ')));
    });

    test('message is optional', () {
      expect(
        WhatsAppConfig.chatUri(_validIntl, message: null).toString(),
        'https://wa.me/$_validDigits',
      );
      expect(
        WhatsAppConfig.chatUri(_validIntl, message: '  ').toString(),
        'https://wa.me/$_validDigits',
      );
    });

    test('no link is ever built for a missing or invalid number', () {
      expect(WhatsAppConfig.chatUri(null), isNull);
      expect(WhatsAppConfig.chatUri('12345'), isNull);
    });

    test('the supplied number builds a wa.me link', () {
      final uri = WhatsAppConfig.chatUri(CompanyInfo.whatsappNumber);
      expect(uri, isNotNull);
      expect(uri!.host, 'wa.me');
      expect(uri.path, '/917897789731');
    });
  });

  group('WhatsApp button visibility', () {
    test('valid number: active in every build', () {
      for (final preview in [true, false]) {
        expect(
          WhatsAppConfig.modeFor(_validIntl, preview: preview),
          WhatsAppButtonMode.active,
        );
      }
    });

    test('missing/invalid number: placeholder in preview, hidden in '
        'production', () {
      for (final n in [null, '123']) {
        expect(
          WhatsAppConfig.modeFor(n, preview: true),
          WhatsAppButtonMode.placeholder,
        );
        expect(
          WhatsAppConfig.modeFor(n, preview: false),
          WhatsAppButtonMode.hidden,
        );
      }
    });
  });

  group('social link verification', () {
    SocialLink link(SocialPlatform p, String? url) => SocialLink(p, url);

    test('accepts https profile URLs on the platform domain', () {
      for (final (p, url) in [
        (SocialPlatform.facebook, 'https://www.facebook.com/example-page'),
        (SocialPlatform.instagram, 'https://instagram.com/example'),
        (SocialPlatform.linkedIn, 'https://www.linkedin.com/company/example'),
        (SocialPlatform.linkedIn, 'https://in.linkedin.com/company/example'),
        (SocialPlatform.youtube, 'https://www.youtube.com/@example'),
      ]) {
        expect(link(p, url).verifiedUri, Uri.parse(url), reason: url);
      }
    });

    test('rejects missing, insecure, foreign-domain and homepage URLs', () {
      for (final (p, url) in [
        (SocialPlatform.facebook, null),
        (SocialPlatform.facebook, ''),
        (SocialPlatform.facebook, 'http://www.facebook.com/example'),
        (SocialPlatform.facebook, 'https://facebook.com.evil.example/x'),
        (SocialPlatform.facebook, 'https://notfacebook.com/x'),
        (SocialPlatform.instagram, 'https://www.facebook.com/example'),
        (SocialPlatform.linkedIn, 'https://www.linkedin.com/'),
        (SocialPlatform.youtube, 'https://user@youtube.com/@x'),
        (SocialPlatform.youtube, 'not a url'),
      ]) {
        expect(link(p, url).verifiedUri, isNull, reason: '$url');
      }
    });

    test('production shows verified links only; preview shows all', () {
      const all = [
        SocialLink(SocialPlatform.facebook, null),
        SocialLink(
          SocialPlatform.linkedIn,
          'https://www.linkedin.com/company/example',
        ),
      ];
      expect(
        SocialMediaConfig.visible(all, preview: false).map((l) => l.platform),
        [SocialPlatform.linkedIn],
      );
      expect(SocialMediaConfig.visible(all, preview: true), all);
    });
  });
}
