/// Official Ranjana Group social media profiles — the single place to edit.
///
/// PLACEHOLDER — BUSINESS DATA REQUIRED: no official profile URLs have been
/// supplied, so every URL is `null`. Never fill these with guessed or
/// look-alike accounts: enter only URLs the company has confirmed.
///
/// A URL is only treated as verified when it is `https`, on the platform's
/// own domain and points to a specific profile (non-empty path) — see
/// [SocialLink.verifiedUri]. Unverified links are never rendered as links:
/// production builds hide them; preview builds show a greyed, non-clickable
/// "URL pending" icon.
library;

enum SocialPlatform {
  facebook('Facebook', {'facebook.com'}),
  instagram('Instagram', {'instagram.com'}),
  linkedIn('LinkedIn', {'linkedin.com'}),
  youtube('YouTube', {'youtube.com'});

  const SocialPlatform(this.label, this.domains);

  final String label;

  /// Registrable domains accepted for this platform (subdomains such as
  /// `www.` or `in.` are allowed).
  final Set<String> domains;

  bool acceptsHost(String host) {
    final h = host.toLowerCase();
    return domains.any((d) => h == d || h.endsWith('.$d'));
  }
}

class SocialLink {
  const SocialLink(this.platform, this.url);

  final SocialPlatform platform;

  /// Official profile URL, or null while not supplied.
  final String? url;

  /// The profile URL if it passes verification, otherwise null.
  Uri? get verifiedUri {
    final raw = url?.trim();
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
      return null;
    }
    if (!platform.acceptsHost(uri.host)) return null;
    // Must point to a profile, not the platform's home page.
    if (uri.pathSegments.where((s) => s.isNotEmpty).isEmpty) return null;
    return uri;
  }

  bool get isVerified => verifiedUri != null;
}

abstract final class SocialMediaConfig {
  /// Display order is the order of this list.
  static const links = <SocialLink>[
    SocialLink(SocialPlatform.facebook, null), // PLACEHOLDER
    SocialLink(SocialPlatform.instagram, null), // PLACEHOLDER
    SocialLink(SocialPlatform.linkedIn, null), // PLACEHOLDER
    SocialLink(SocialPlatform.youtube, null), // PLACEHOLDER
  ];

  /// Links to render: verified ones only in production; all (with pending
  /// ones shown as non-clickable placeholders) in preview builds.
  static List<SocialLink> visible(
    List<SocialLink> all, {
    required bool preview,
  }) => preview ? all : all.where((l) => l.isVerified).toList();
}
