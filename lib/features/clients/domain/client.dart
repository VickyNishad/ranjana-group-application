import 'package:flutter/foundation.dart';

/// A client organisation that may be named on the website.
///
/// IMPORTANT: naming a client is a public business claim. A client must
/// only be marked [verified] after Ranjana Group confirms BOTH the
/// relationship AND written permission to disclose it publicly. Logos are
/// third-party trademarks and need separate written permission.
class Client {
  const Client({
    required this.name,
    this.legalName,
    this.profile,
    this.verified = false,
    this.logoAsset,
    this.description,
    this.website,
  });

  /// Short display name, e.g. "BPCL".
  final String name;

  /// Full company name from public sources.
  final String? legalName;

  /// Neutral PUBLIC company profile (who the company is), from public
  /// information. Must NOT describe any relationship with Ranjana Group.
  final String? profile;

  /// Relationship confirmed AND public disclosure permitted.
  final bool verified;

  /// Logo file — only with written permission from the trademark owner.
  final String? logoAsset;

  /// Relationship description (what Ranjana Group supplies, since when…).
  /// Shown only for verified clients.
  final String? description;
  final String? website;

  /// Logo/description/website are only ever exposed for verified clients,
  /// even if values were entered prematurely.
  String? get publicLogo => verified ? logoAsset : null;
  String? get publicDescription => verified ? description : null;
  String? get publicWebsite => verified ? website : null;
}

/// Decides which clients may be shown.
///
/// * Production builds: verified clients only (the section is hidden when
///   none are verified).
/// * Local preview (debug builds, or a build made with
///   `--dart-define=PREVIEW_UNVERIFIED=true`): all clients, with an
///   "UNVERIFIED — NOT FOR PUBLICATION" warning on the section.
///
/// Preview visibility is a design aid only — it is NOT evidence of any
/// business relationship.
abstract final class ClientVisibility {
  static const _previewFlag = bool.fromEnvironment('PREVIEW_UNVERIFIED');

  /// True in debug builds or explicit preview builds; false in normal
  /// release (production) builds.
  static bool get isPreviewBuild => kDebugMode || _previewFlag;

  /// Clients to render for the given build mode.
  static List<Client> visible(List<Client> all, {required bool preview}) =>
      preview ? all : all.where((c) => c.verified).toList();

  /// Whether the "UNVERIFIED — NOT FOR PUBLICATION" banner is required.
  static bool needsUnverifiedBanner(List<Client> shown) =>
      shown.any((c) => !c.verified);

  static const unverifiedBanner = 'UNVERIFIED — NOT FOR PUBLICATION';
}
