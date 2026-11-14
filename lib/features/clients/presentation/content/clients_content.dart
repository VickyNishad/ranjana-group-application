import '../../domain/client.dart';

/// Major Clients section copy and data.
///
/// The names below were SUPPLIED by Ranjana Group but the relationships and
/// permission to disclose them are NOT YET VERIFIED. Every entry is
/// `verified: false`, so:
/// * normal production builds hide the whole section;
/// * local preview builds show the cards under an
///   "UNVERIFIED — NOT FOR PUBLICATION" warning.
///
/// `legalName` and `profile` are neutral PUBLIC facts about each company
/// (who they are). They deliberately say nothing about any relationship
/// with Ranjana Group. Relationship text goes in `description` and is shown
/// only once the client is verified.
///
/// Logos: none are included. They are third-party trademarks; add a logo
/// file only with written permission from the trademark owner.
abstract final class ClientsContent {
  static const eyebrow = 'Major Clients';
  static const title = 'Our clients';
  static const intro =
      'Organisations Ranjana Group works with. Shown only with permission.';

  static const clients = <Client>[
    Client(
      name: 'BPCL',
      legalName: 'Bharat Petroleum Corporation Limited',
      profile:
          'Government of India-owned oil and gas company headquartered in '
          'Mumbai, engaged in refining and marketing of petroleum products.',
    ),
    Client(
      name: 'IOCL',
      legalName: 'Indian Oil Corporation Limited',
      profile:
          'Government of India-owned oil and gas company headquartered in '
          'New Delhi, engaged in refining, pipelines and fuel marketing.',
    ),
    Client(
      name: 'HPCL',
      legalName: 'Hindustan Petroleum Corporation Limited',
      profile:
          'Indian oil and gas company headquartered in Mumbai, engaged in '
          'refining and marketing of petroleum products; a subsidiary of '
          'ONGC.',
    ),
    Client(
      name: 'Jio-bp',
      legalName: 'Reliance BP Mobility Limited',
      profile:
          'Fuels and mobility joint venture between Reliance Industries and '
          'bp, operating fuel retail and lubricants businesses in India.',
    ),
    Client(
      name: 'Gulf Oil',
      legalName: 'Gulf Oil Lubricants India Limited',
      profile:
          'Lubricants manufacturer and marketer in India, part of the '
          'Hinduja Group.',
    ),
  ];
}
