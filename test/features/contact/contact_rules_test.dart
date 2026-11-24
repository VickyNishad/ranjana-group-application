import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/features/contact/domain/contact_details.dart';
import 'package:ranjana_group/features/contact/presentation/widgets/contact_channels.dart';
import 'package:ranjana_group/features/industries/presentation/content/industries_content.dart';
import 'package:ranjana_group/features/legal/presentation/content/legal_content.dart';

void main() {
  group('contact channels', () {
    test('company contact details come from CompanyInfo', () {
      final d = ContactDetails.fromCompanyInfo();
      expect(d.phone, CompanyInfo.businessPhone);
      expect(d.email, CompanyInfo.enquiryEmail);
      // Shown formatted; links are built from the digits only.
      expect(d.whatsapp, CompanyInfo.whatsappDisplay);
      expect(d.mapLocation, CompanyInfo.mapsQuery);
    });

    test('no links are generated for missing values', () {
      for (final c in ContactChannel.fromDetails(const ContactDetails())) {
        expect(c.value, isNull, reason: c.label);
        expect(c.link, isNull, reason: c.label);
      }
    });

    test('links are generated for real values', () {
      // Test-only sample values (not real contact details).
      final channels = {
        for (final c in ContactChannel.fromDetails(
          const ContactDetails(
            phone: '+91 00000 00000',
            whatsapp: '+91 00000 00000',
            email: 'test@example.invalid',
          ),
        ))
          c.label: c.link?.toString(),
      };
      expect(channels['Phone'], 'tel:+910000000000');
      expect(channels['Email'], startsWith('mailto:test@example.invalid'));
      expect(channels['WhatsApp'], startsWith('https://wa.me/910000000000'));
      expect(channels['Address'], isNull); // addresses are never links
    });

    test('map location prefers explicit query over address', () {
      expect(
        const ContactDetails(address: 'A', mapsQuery: 'Q').mapLocation,
        'Q',
      );
      expect(const ContactDetails(address: 'A').mapLocation, 'A');
    });
  });

  test('industry sectors are not guessed', () {
    for (final s in IndustriesContent.sectors) {
      expect(s.name, isNull);
      expect(s.description, isNull);
    }
  });

  test('legal documents are unpublished drafts', () {
    for (final doc in [LegalContent.privacy, LegalContent.terms]) {
      expect(doc.lastUpdated, isNull, reason: doc.title);
      expect(doc.sections, isNotEmpty);
    }
    expect(LegalContent.draftNotice, contains('REQUIRES LEGAL REVIEW'));
  });
}
