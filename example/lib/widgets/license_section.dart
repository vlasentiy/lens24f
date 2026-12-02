import 'package:flutter/material.dart';
import 'package:lens24f_example/integration/example_lens24.dart';
import 'package:lens24f_example/widgets/bullet_line.dart';
import 'package:lens24f_example/widgets/demo_code_block.dart';
import 'package:lens24f_example/widgets/demo_subheading.dart';
import 'package:lens24f_example/widgets/expandable_tile.dart';

class LicenseSection extends StatelessWidget {
  const LicenseSection({
    super.key,
    required this.expanded,
    required this.onExpandedChanged,
    required this.usingLicenseKey,
    required this.bootstrapping,
    required this.initError,
  });

  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final bool usingLicenseKey;
  final bool bootstrapping;
  final String? initError;

  static const _licensedRunSnippet =
      'flutter run --dart-define=LENS24_LICENSE=L24.1.your.payload.and.signature';

  static const _evaluationInitSnippet = 'await Lens24f.init();';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bodyMuted = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    if (initError != null) {
      return ExpandableTile(
        leadingIcon: Icons.key_off_outlined,
        title: 'License',
        subtitle: 'Init failed',
        expanded: expanded,
        onExpandedChanged: onExpandedChanged,
        children: [
          Text(
            initError!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
            ),
          ),
          const DemoSubheading('What to check'),
          const BulletLine(
            text:
                'Key format starts with L24.1 and must be issued for this app’s '
                'iOS bundle ID and Android applicationId.',
          ),
          const BulletLine(
            text:
                'Do not commit keys; use --dart-define, '
                '--dart-define-from-file=license.local.json, or CI secrets '
                '(see assets/license.local.example.txt in this example).',
          ),
          const BulletLine(
            text:
                'To try the scanner without a key, omit LENS24_LICENSE and use '
                'evaluation mode (trial and watermark).',
          ),
          const BulletLine(
            text:
                'You can still tap Scan a card—evaluation mode is enforced when '
                'the scanner opens.',
          ),
          const DemoSubheading('Evaluation init'),
          const DemoCodeBlock(code: _evaluationInitSnippet),
        ],
      );
    }

    final modeLabel = bootstrapping
        ? 'Checking…'
        : usingLicenseKey
        ? 'Licensed'
        : 'Evaluation';

    return ExpandableTile(
      leadingIcon: Icons.verified_user_outlined,
      title: 'License',
      subtitle: modeLabel,
      expanded: expanded,
      onExpandedChanged: onExpandedChanged,
      children: [
        Text(
          usingLicenseKey
              ? 'A license key was loaded for this build (LENS24_LICENSE, '
                    '--dart-define-from-file, or assets/license.local.txt).'
              : 'No license key was provided. The SDK runs in evaluation mode '
                    'with a time-limited trial and on-screen watermark.',
          style: bodyMuted,
        ),
        const DemoSubheading('Production'),
        Text(
          'Request a license for App Store and Play release. Pricing depends on your app; many small projects get one free. Keys '
          'are verified offline and are bound to your bundle ID / applicationId.',
          style: bodyMuted,
        ),
        const SizedBox(height: 8),
        const DemoCodeBlock(code: exampleInitLicenseSnippet),
        const DemoCodeBlock(code: _licensedRunSnippet),
        const DemoSubheading('Evaluation'),
        Text(
          'Omit the license argument for technical assessment only—not for '
          'production deployment.',
          style: bodyMuted,
        ),
        const DemoCodeBlock(code: _evaluationInitSnippet),
        const DemoSubheading('Licensing contact'),
        Text(
          'Quotes and evaluation keys: vlas.artanov@gmail.com',
          style: bodyMuted,
        ),
        const SizedBox(height: 4),
        Text(
          'Full terms and setup: doc/INTEGRATION.md and LICENSE in the plugin '
          'repository.',
          style: bodyMuted,
        ),
      ],
    );
  }
}
