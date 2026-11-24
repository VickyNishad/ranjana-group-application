import 'package:flutter/widgets.dart';

/// Brand glyphs (WhatsApp, social networks) from the bundled Font Awesome
/// Free Brands font (assets/fonts/FontAwesome-Brands-400.otf).
///
/// Only this one icon font is shipped: the full font_awesome_flutter package
/// also loaded its Solid and Regular fonts (about 500 KB) on every visit,
/// although the site uses brand icons only.
abstract final class BrandIcons {
  static const _family = 'FontAwesomeBrands';

  static const whatsapp = IconData(0xf232, fontFamily: _family);
  static const facebookF = IconData(0xf39e, fontFamily: _family);
  static const instagram = IconData(0xf16d, fontFamily: _family);
  static const linkedinIn = IconData(0xf0e1, fontFamily: _family);
  static const youtube = IconData(0xf167, fontFamily: _family);
}

/// Draws a [BrandIcons] glyph exactly as font_awesome_flutter's FaIcon did:
/// the glyph at its natural width (Font Awesome glyphs are not square), one
/// line of [size] high, vertically centred.
class BrandIcon extends StatelessWidget {
  const BrandIcon(this.icon, {super.key, this.size, this.color});

  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final iconSize = size ?? theme.size ?? kDefaultFontSize;
    var iconColor = color ?? theme.color!;
    final opacity = theme.opacity ?? 1.0;
    if (opacity != 1.0) {
      iconColor = iconColor.withValues(alpha: iconColor.a * opacity);
    }
    return ExcludeSemantics(
      child: RichText(
        overflow: TextOverflow.visible,
        textDirection: Directionality.of(context),
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            inherit: false,
            color: iconColor,
            fontSize: iconSize,
            fontFamily: icon.fontFamily,
            shadows: theme.shadows,
            height: 1.0,
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
      ),
    );
  }
}
