import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/utils/contact_links.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../core/widgets/site_section.dart';
import '../../domain/contact_details.dart';
import '../providers/contact_details_provider.dart';

/// One contact method: label, value and (only for real values) a link.
/// Dummy values ([CompanyInfo.demoValues]) are shown with a DEMO DATA tag
/// and never linked.
class ContactChannel {
  const ContactChannel({
    required this.icon,
    required this.label,
    required this.value,
    this.link,
    this.linkLabel,
  });

  final IconData icon;
  final String label;

  /// Null = not yet supplied (renders the placeholder, no link).
  final String? value;
  final Uri? link;

  /// Accessible description of the link action.
  final String? linkLabel;

  /// Builds the channel list from [details]; links exist only for values
  /// that are actually present.
  static List<ContactChannel> fromDetails(ContactDetails details) => [
    ContactChannel(
      icon: Icons.mail_outline,
      label: 'Email',
      value: details.email,
      link: details.email == null || CompanyInfo.isDemo(details.email)
          ? null
          : ContactLinks.mailto(details.email!, subject: 'Product enquiry'),
      linkLabel: 'Send an email',
    ),
    ContactChannel(
      icon: Icons.phone_outlined,
      label: 'Phone',
      value: details.phone,
      link: details.phone == null || CompanyInfo.isDemo(details.phone)
          ? null
          : ContactLinks.tel(details.phone!),
      linkLabel: 'Call',
    ),
    ContactChannel(
      icon: Icons.chat_outlined,
      label: 'WhatsApp',
      value: details.whatsapp,
      link: details.whatsapp == null || CompanyInfo.isDemo(details.whatsapp)
          ? null
          : ContactLinks.whatsapp(
              details.whatsapp!,
              text: 'Hello Ranjana Group, I would like a quotation.',
            ),
      linkLabel: 'Chat on WhatsApp',
    ),
    ContactChannel(
      icon: Icons.location_on_outlined,
      label: 'Address',
      value: details.address == null
          ? null
          : '${CompanyInfo.legalEntityName}\n${CompanyInfo.recognition}\n'
                '${details.address}',
    ),
    if (details.gstin != null)
      ContactChannel(
        icon: Icons.receipt_long_outlined,
        label: 'GSTIN',
        value: details.gstin,
      ),
    ContactChannel(
      icon: Icons.schedule_outlined,
      label: 'Office hours',
      value: details.officeHours,
    ),
  ];
}

/// Vertical list of contact channels. Adapts to the section tone.
class ContactChannelList extends ConsumerWidget {
  const ContactChannelList({super.key, this.compact = false});

  /// Smaller variant for the footer.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channels = ContactChannel.fromDetails(
      ref.watch(contactDetailsProvider),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in channels)
          // Unsupplied details (e.g. office hours) are left out, not shown
          // as placeholders.
          if (c.value != null && (!compact || c.label != 'Office hours'))
            _ChannelRow(channel: c, compact: compact),
      ],
    );
  }
}

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({required this.channel, required this.compact});

  final ContactChannel channel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;
    final missing = channel.value == null;
    final valueStyle = missing
        ? text.labelMedium?.copyWith(
            color: tone.accent,
            fontWeight: FontWeight.w600,
          )
        // Footer (compact) uses the smaller size so the multi-line address
        // stays in proportion with the other links.
        : (compact ? text.bodySmall : text.bodyMedium)?.copyWith(
            color: tone.foreground,
            height: 1.5,
            fontWeight: channel.link != null ? FontWeight.w600 : null,
            decoration: channel.link != null ? TextDecoration.underline : null,
            decorationColor: tone.accent,
          );

    final valueText = Text(
      CompanyInfo.display(channel.value),
      key: Key('contact-${channel.label}'),
      style: valueStyle,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: compact ? AppSpacing.sm : AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact) ...[
            Icon(channel.icon, color: tone.accent),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  channel.label,
                  style: text.bodySmall?.copyWith(color: tone.body),
                ),
                if (CompanyInfo.isDemo(channel.value))
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [valueText, const _DemoTag()],
                  )
                else if (channel.label == 'GSTIN')
                  _CopyableValue(value: channel.value!, child: valueText)
                else if (channel.link == null)
                  valueText
                else
                  Semantics(
                    link: true,
                    label: '${channel.linkLabel}: ${channel.value}',
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => openExternalUrl(channel.link.toString()),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 32),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: 1,
                          child: valueText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small DEMO DATA tag shown after dummy contact values.
class _DemoTag extends StatelessWidget {
  const _DemoTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('contact-demo-tag'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
      ),
      child: Text(
        kDemoDataLabel,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.noticeText,
          fontSize: 10,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Value with a small copy button (e.g. GSTIN), confirming with a snack bar.
class _CopyableValue extends StatelessWidget {
  const _CopyableValue({required this.value, required this.child});

  final String value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SelectableText.rich(
            TextSpan(text: value),
            style: (child as Text).style,
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        IconButton(
          key: Key('copy-$value'),
          tooltip: 'Copy GSTIN',
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          color: tone.accent,
          icon: const Icon(Icons.content_copy_rounded),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: value));
            if (!context.mounted) return;
            ScaffoldMessenger.maybeOf(context)
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('GSTIN copied'),
                  duration: Duration(seconds: 2),
                ),
              );
          },
        ),
      ],
    );
  }
}
