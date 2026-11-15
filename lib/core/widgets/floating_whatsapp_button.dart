import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../app/theme/app_colors.dart';
import '../constants/whatsapp_config.dart';

/// Round WhatsApp click-to-chat button. Positioning is NOT handled here —
/// the shell's floating-actions layer pins it to the viewport.
///
/// * [WhatsAppButtonMode.active]: WhatsApp green, opens [uri].
/// * [WhatsAppButtonMode.placeholder]: grey, disabled, "!" badge and a
///   placeholder tooltip; never clickable.
/// * [WhatsAppButtonMode.hidden]: renders nothing.
class FloatingWhatsAppButton extends StatefulWidget {
  const FloatingWhatsAppButton({
    super.key,
    required this.mode,
    required this.uri,
    required this.size,
    required this.onOpen,
  });

  final WhatsAppButtonMode mode;
  final Uri? uri;

  /// Diameter of the round button (excluding the focus ring).
  final double size;
  final Future<bool> Function(String url) onOpen;

  /// Width of the (always reserved) focus-ring gap around the button.
  static const ringWidth = 3.0;

  @override
  State<FloatingWhatsAppButton> createState() => _FloatingWhatsAppButtonState();
}

class _FloatingWhatsAppButtonState extends State<FloatingWhatsAppButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    if (widget.mode == WhatsAppButtonMode.hidden) {
      return const SizedBox.shrink();
    }
    final active =
        widget.mode == WhatsAppButtonMode.active && widget.uri != null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final message = active
        ? WhatsAppConfig.tooltip
        : WhatsAppConfig.placeholderTooltip;

    final circle = Material(
      color: active ? AppColors.whatsappGreen : AppColors.whatsappPlaceholder,
      shape: const CircleBorder(),
      elevation: _hovered && active ? 10 : 6,
      shadowColor: AppColors.shadowStrong,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('whatsapp-button-ink'),
        customBorder: const CircleBorder(),
        onTap: active ? () => widget.onOpen(widget.uri.toString()) : null,
        onHover: (v) => setState(() => _hovered = v),
        onFocusChange: (v) => setState(() => _focused = v),
        child: SizedBox.square(
          dimension: widget.size,
          child: Center(
            child: FaIcon(
              FontAwesomeIcons.whatsapp,
              size: widget.size * 0.54,
              color: active
                  ? AppColors.white
                  : AppColors.white.withValues(alpha: 0.8),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      key: const Key('whatsapp-button'),
      container: true,
      button: true,
      enabled: active,
      label: active ? '$message (opens WhatsApp)' : message,
      excludeSemantics: true,
      onTap: active ? () => widget.onOpen(widget.uri.toString()) : null,
      child: Tooltip(
        message: message,
        preferBelow: false,
        child: AnimatedScale(
          scale: _hovered && active ? 1.08 : 1,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Fixed-size ring slot: focus never changes the footprint.
              Container(
                padding: const EdgeInsets.all(FloatingWhatsAppButton.ringWidth),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _focused ? AppColors.primary : Colors.transparent,
                    width: FloatingWhatsAppButton.ringWidth,
                  ),
                ),
                child: circle,
              ),
              if (!active)
                const Positioned(
                  key: Key('whatsapp-placeholder-badge'),
                  top: 0,
                  right: 0,
                  child: _PlaceholderBadge(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderBadge extends StatelessWidget {
  const _PlaceholderBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 1.5),
      ),
      child: const Text(
        '!',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
