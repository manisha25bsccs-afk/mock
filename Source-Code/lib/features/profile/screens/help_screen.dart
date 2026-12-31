import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class _FaqItem {
  const _FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;
}

const _faqs = [
  _FaqItem(
    question: 'How do I book a grooming appointment?',
    answer:
        'Open the Schedule tab, pick your pet, choose a grooming package and size tier, select a date & time slot, add your address, and confirm.',
  ),
  _FaqItem(
    question: 'Can I reschedule or cancel a booking?',
    answer:
        'Yes. Open any upcoming visit in the Bookings tab and tap Details to reschedule the date/time or cancel with a reason.',
  ),
  _FaqItem(
    question: 'Are groomer profiles and GPS tracking live?',
    answer:
        'This MVP uses clearly labelled sample groomer profiles and simulated GPS tracking until live backend telemetry is connected.',
  ),
  _FaqItem(
    question: 'Which promo codes can I try?',
    answer:
        'Use PAW20 (20% off), GROOM10 (10% off), or SPA150 (₹150 off) on the Schedule screen before confirming.',
  ),
  _FaqItem(
    question: 'Where are my pet photos and notes stored?',
    answer:
        'All profiles, notes, preferences, photos, and settings are stored locally on your device using SharedPreferences.',
  ),
];

/// Help & Support screen with expandable FAQs and sample contact channels.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sample $label copied: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Help & Support',
          subtitle: 'FAQs & sample contact options',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            const SectionHeader(title: 'Frequently Asked Questions'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < _faqs.length; i++) ...[
                    ExpansionTile(
                      title: Text(
                        _faqs[i].question,
                        style: context.textTheme.titleSmall,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _faqs[i].answer,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (i < _faqs.length - 1)
                      Divider(height: 1, color: colors.border),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(
              title: 'Contact Support',
              subtitle: 'Sample contact details for demo use',
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.phone_outlined, color: colors.accent),
                    title: const Text('+91 80000 00001'),
                    subtitle: const Text('Sample helpline · Mon–Sun, 9 AM – 8 PM'),
                    trailing: const Icon(Icons.copy_rounded, size: 18),
                    onTap: () =>
                        _copy(context, '+91 80000 00001', 'helpline'),
                  ),
                  Divider(height: 1, color: colors.border),
                  ListTile(
                    leading:
                        Icon(Icons.mail_outline_rounded, color: colors.accent),
                    title: const Text('support.sample@groomgo.example'),
                    subtitle: const Text('Sample email · tap to copy'),
                    trailing: const Icon(Icons.copy_rounded, size: 18),
                    onTap: () => _copy(
                      context,
                      'support.sample@groomgo.example',
                      'email',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
