import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/utils/contact_links.dart';

void main() {
  test('tel keeps leading + and digits only', () {
    expect(ContactLinks.tel('+91 98765-43210').toString(), 'tel:+919876543210');
    expect(ContactLinks.tel('(022) 1234 5678').toString(), 'tel:02212345678');
  });

  test('mailto encodes the subject', () {
    expect(
      ContactLinks.mailto(
        ' sales@example.com ',
        subject: 'Product enquiry',
      ).toString(),
      'mailto:sales@example.com?subject=Product%20enquiry',
    );
    expect(ContactLinks.mailto('a@b.co').toString(), 'mailto:a@b.co');
  });

  test('whatsapp uses wa.me with digits only and encoded text', () {
    final uri = ContactLinks.whatsapp('+91 98765 43210', text: 'Hi there');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/919876543210');
    expect(uri.queryParameters['text'], 'Hi there');
  });

  test('maps search uses the official URL scheme', () {
    final uri = ContactLinks.mapsSearch('Plot 1, Industrial Area');
    expect(uri.toString(), startsWith('https://www.google.com/maps/search/?'));
    expect(uri.queryParameters, {
      'api': '1',
      'query': 'Plot 1, Industrial Area',
    });
  });
}
