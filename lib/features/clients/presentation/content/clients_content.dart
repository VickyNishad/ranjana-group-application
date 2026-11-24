// Major Clients section: logos only (no names or descriptions on screen).
// Logos supplied by Ranjana Group (Nov 2026). Written permission from each
// company to use its logo should be on file before publishing.

/// A client logo (image only; [name] is the screen-reader label).
class ClientLogo {
  const ClientLogo(this.name, this.asset);
  final String name;
  final String asset;
}

abstract final class ClientsContent {
  /// Logos shown on the home page.
  static const logos = [
    ClientLogo('Bharat Petroleum', 'assets/images/clients/bpcl.png'),
    ClientLogo('Hindustan Petroleum', 'assets/images/clients/hpcl.png'),
    ClientLogo('IndianOil', 'assets/images/clients/indianoil.png'),
  ];

  /// Tile shown after the logos.
  static const moreCount = '10+';
  static const moreLabel = 'Others';

  static const eyebrow = 'Major Clients';
  static const title = 'Our clients';
}
