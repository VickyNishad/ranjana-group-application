import '../../../core/constants/app_config.dart';

/// Status of permission to display a company's logo (a third-party
/// trademark) on the Ranjana Group website.
enum ImagePermissionStatus {
  notRequested('Not requested'),
  requested('Requested — awaiting reply'),
  granted('Granted in writing'),
  denied('Denied');

  const ImagePermissionStatus(this.label);
  final String label;
}

/// A company that may be presented as a Ranjana Group client.
///
/// IMPORTANT: naming a client is a public business claim. A company is
/// only shown in production when BOTH [relationshipVerified] and
/// [publicDisclosureApproved] are true. A logo is shown only when
/// [imagePermissionStatus] is [ImagePermissionStatus.granted].
///
/// [shortDescription] is neutral, general information about the company
/// (who it is) from its official sources. It must NOT describe or imply any
/// relationship with Ranjana Group.
class Client {
  const Client({
    required this.id,
    required this.shortName,
    required this.companyName,
    required this.shortDescription,
    this.logoAssetPath,
    this.officialWebsite,
    this.imageSourceUrl,
    this.imagePermissionStatus = ImagePermissionStatus.notRequested,
    this.relationshipVerified = false,
    this.publicDisclosureApproved = false,
    this.descriptionSources = const [],
  });

  /// Stable identifier (also used for keys), e.g. `bpcl`.
  final String id;

  /// Common short name shown as the card title, e.g. "BPCL".
  final String shortName;

  /// Official registered company name.
  final String companyName;

  /// General company description (30–50 words), not relationship text.
  final String shortDescription;

  /// Local logo file. Only rendered with written permission.
  final String? logoAssetPath;

  /// Verified official website (https).
  final String? officialWebsite;

  /// Where the logo file was obtained (for the permission record).
  final String? imageSourceUrl;

  final ImagePermissionStatus imagePermissionStatus;

  /// Ranjana Group has confirmed the business relationship.
  final bool relationshipVerified;

  /// The company has approved being named publicly as a client.
  final bool publicDisclosureApproved;

  /// Sources used for [shortDescription] (audit trail; not rendered).
  final List<String> descriptionSources;

  /// May appear on the production website.
  bool get isPublishable => relationshipVerified && publicDisclosureApproved;

  /// The logo to render, or null (placeholder frame) without permission.
  String? get displayLogo =>
      imagePermissionStatus == ImagePermissionStatus.granted
      ? logoAssetPath
      : null;

  /// The website link to render, or null if not a valid https URL.
  Uri? get websiteUri {
    final uri = Uri.tryParse(officialWebsite ?? '');
    return (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty)
        ? uri
        : null;
  }
}

/// Decides which clients may be shown.
///
/// * Production builds: publishable clients only (the section is hidden
///   when none qualify).
/// * Local preview (debug builds, or a build made with
///   `--dart-define=PREVIEW_UNVERIFIED=true`): all clients, under an
///   "UNVERIFIED — NOT FOR PUBLICATION" warning.
///
/// Preview visibility is a design aid only — it is NOT evidence of any
/// business relationship.
abstract final class ClientVisibility {
  /// True in debug builds or explicit preview builds; false in normal
  /// release (production) builds.
  static bool get isPreviewBuild => AppConfig.isPreviewBuild;

  /// Clients to render for the given build mode.
  static List<Client> visible(List<Client> all, {required bool preview}) =>
      preview ? all : all.where((c) => c.isPublishable).toList();

  /// Whether the "UNVERIFIED — NOT FOR PUBLICATION" banner is required.
  static bool needsUnverifiedBanner(List<Client> shown) =>
      shown.any((c) => !c.isPublishable);

  static const unverifiedBanner = 'UNVERIFIED — NOT FOR PUBLICATION';
}
