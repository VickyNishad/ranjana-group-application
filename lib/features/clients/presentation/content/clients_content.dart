import '../../domain/client.dart';

/// Major Clients section copy and data.
///
/// The five companies were supplied by Ranjana Group. On 15 Nov 2026 the
/// site owner CONFIRMED that all five are real clients and that they may be
/// named publicly, so every entry has `relationshipVerified: true` and
/// `publicDisclosureApproved: true` and the section is shown on the live
/// site. Remove a client (or set both flags to false) if that changes.
///
/// Descriptions are general public information about each company,
/// written from the official sources listed in `descriptionSources`
/// (researched Nov 2026). They say nothing about Ranjana Group.
///
/// Logos: NONE included. No company publishes a licence for third-party
/// use of its logo; written permission must be obtained first. When it is
/// granted: add the supplied file under assets/images/clients/, set
/// `logoAssetPath`, `imageSourceUrl` and
/// `imagePermissionStatus: ImagePermissionStatus.granted`.
/// A client logo (image only; [name] is the screen-reader label).
class ClientLogo {
  const ClientLogo(this.name, this.asset);
  final String name;
  final String asset;
}

abstract final class ClientsContent {
  /// Logos supplied by Ranjana Group (Nov 2026), shown on the home page.
  static const logos = [
    ClientLogo('Bharat Petroleum', 'assets/images/clients/bpcl.png'),
    ClientLogo('Hindustan Petroleum', 'assets/images/clients/hpcl.png'),
    ClientLogo('IndianOil', 'assets/images/clients/indianoil.png'),
  ];

  static const eyebrow = 'Major Clients';
  static const title = 'Our clients';
  static const intro =
      'Organisations Ranjana Group works with. Shown only with permission.';

  /// Preview-only note under the heading.
  static const generalInfoNote =
      'Descriptions are general company information from official public '
      'sources. They are not evidence of a relationship with Ranjana Group.';

  static const clients = <Client>[
    Client(
      id: 'bpcl',
      shortName: 'BPCL',
      companyName: 'Bharat Petroleum Corporation Limited',
      shortDescription:
          'A Maharatna public sector oil company operating refineries at '
          'Mumbai, Kochi and Bina. BPCL markets fuels through a nationwide '
          'network of more than 20,000 fuel stations, alongside LPG under the '
          'Bharatgas brand, MAK lubricants, aviation fuel, natural gas and '
          'pipelines.',
      officialWebsite: 'https://www.bharatpetroleum.in',
      relationshipVerified: true, // confirmed by site owner 2026-11-15
      publicDisclosureApproved: true, // confirmed by site owner 2026-11-15
      descriptionSources: [
        'https://www.bharatpetroleum.in/about-bpcl/our-journey',
      ],
    ),
    Client(
      id: 'iocl',
      shortName: 'IOCL',
      companyName: 'Indian Oil Corporation Limited',
      shortDescription:
          "India's flagship Maharatna national oil company and the country's "
          'largest refiner, founded in 1959. IndianOil\'s business spans the '
          'hydrocarbon value chain, including refining, pipelines, fuel '
          'marketing, petrochemicals, natural gas, and exploration and '
          'production.',
      officialWebsite: 'https://iocl.com',
      relationshipVerified: true, // confirmed by site owner 2026-11-15
      publicDisclosureApproved: true, // confirmed by site owner 2026-11-15
      descriptionSources: [
        'https://iocl.com/pages/our-business-overview',
        'https://iocl.com/uploads/Annual_Report-2024-25/about.html',
      ],
    ),
    Client(
      id: 'hpcl',
      shortName: 'HPCL',
      companyName: 'Hindustan Petroleum Corporation Limited',
      shortDescription:
          'A Maharatna public sector oil company and a subsidiary of ONGC. '
          'HPCL operates refineries at Mumbai and Visakhapatnam, holds '
          'interests in joint-venture refineries, and markets fuels, LPG, '
          'lubricants, aviation fuel and petrochemicals across India.',
      officialWebsite: 'https://hindustanpetroleum.com',
      relationshipVerified: true, // confirmed by site owner 2026-11-15
      publicDisclosureApproved: true, // confirmed by site owner 2026-11-15
      descriptionSources: [
        'https://hindustanpetroleum.com/hp-heritage',
        'https://businesstoday.in/current/corporate/government-recognises-ongc-as-promoter-of-hpcl/story/358371.html',
      ],
    ),
    Client(
      id: 'jiobp',
      shortName: 'Jio-bp',
      companyName: 'Reliance BP Mobility Limited',
      shortDescription:
          'The fuels and mobility brand of Reliance BP Mobility Limited, a '
          'joint venture between Reliance Industries (51%) and bp (49%). '
          'Jio-bp operates fuel stations across India offering petrol, '
          'diesel, CNG and electric-vehicle charging.',
      officialWebsite: 'https://www.jiobp.com',
      relationshipVerified: true, // confirmed by site owner 2026-11-15
      publicDisclosureApproved: true, // confirmed by site owner 2026-11-15
      descriptionSources: [
        'https://jiobp.com',
        'https://en.wikipedia.org/wiki/Jio-bp',
      ],
    ),
    Client(
      id: 'gulf_oil',
      shortName: 'Gulf Oil',
      companyName: 'Gulf Oil Lubricants India Limited',
      shortDescription:
          'A Hinduja Group company that manufactures and markets lubricants '
          'for automotive, agricultural and industrial use. It serves retail '
          'customers through a distributor network and supplies business '
          'customers including vehicle manufacturers, fleet operators and '
          'infrastructure firms, and exports to over 25 countries.',
      officialWebsite: 'https://india.gulfoilltd.com',
      relationshipVerified: true, // confirmed by site owner 2026-11-15
      publicDisclosureApproved: true, // confirmed by site owner 2026-11-15
      descriptionSources: ['https://india.gulfoilltd.com/about-us'],
    ),
  ];
}
