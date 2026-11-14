import '../../domain/client.dart';

/// Major Clients section copy and data.
///
/// The names below were SUPPLIED by Ranjana Group but the relationships and
/// permission to disclose them are NOT YET VERIFIED. Every entry is
/// `verified: false` with no logo, description or website, so:
/// * normal production builds hide the whole section;
/// * local preview builds show names only, under an
///   "UNVERIFIED — NOT FOR PUBLICATION" warning.
///
/// Set `verified: true` for a client only after written confirmation of the
/// relationship and of permission for public disclosure. Add a logo only
/// with written permission from the trademark owner.
abstract final class ClientsContent {
  static const eyebrow = 'Major Clients';
  static const title = 'Our clients';
  static const intro =
      'Organisations Ranjana Group works with. Shown only with permission.';

  static const clients = <Client>[
    Client(name: 'BPCL'),
    Client(name: 'IOCL'),
    Client(name: 'HPCL'),
    Client(name: 'Jio-bp'),
    Client(name: 'Gulf Oil'),
  ];
}
