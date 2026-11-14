import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_config.dart';
import '../constants/social_links.dart';
import '../constants/whatsapp_config.dart';
import '../utils/link_launcher.dart';

/// Whether this is a preview build that may show labelled placeholder
/// states (overridable in tests).
final previewBuildProvider = Provider<bool>((ref) => AppConfig.isPreviewBuild);

/// Configured social links (overridable in tests).
final socialLinksSourceProvider = Provider<List<SocialLink>>(
  (ref) => SocialMediaConfig.links,
);

/// Social links to render in this build.
final visibleSocialLinksProvider = Provider<List<SocialLink>>(
  (ref) => SocialMediaConfig.visible(
    ref.watch(socialLinksSourceProvider),
    preview: ref.watch(previewBuildProvider),
  ),
);

/// Verified social links only (for places that never show placeholders,
/// such as the header).
final verifiedSocialLinksProvider = Provider<List<SocialLink>>(
  (ref) =>
      ref.watch(socialLinksSourceProvider).where((l) => l.isVerified).toList(),
);

/// Configured WhatsApp number (overridable in tests).
final whatsAppNumberProvider = Provider<String?>(
  (ref) => WhatsAppConfig.number,
);

/// What the floating WhatsApp button should do in this build.
final whatsAppButtonProvider = Provider<({WhatsAppButtonMode mode, Uri? uri})>((
  ref,
) {
  final number = ref.watch(whatsAppNumberProvider);
  return (
    mode: WhatsAppConfig.modeFor(
      number,
      preview: ref.watch(previewBuildProvider),
    ),
    uri: WhatsAppConfig.chatUri(number),
  );
});

/// Opens external links in a new tab (overridable in tests to capture the
/// URL instead of launching it).
final externalUrlOpenerProvider = Provider<Future<bool> Function(String)>(
  (ref) => openExternalUrl,
);
