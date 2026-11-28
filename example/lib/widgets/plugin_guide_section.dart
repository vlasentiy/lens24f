import 'package:flutter/material.dart';
import 'package:lens24f_example/integration/example_lens24.dart';
import 'package:lens24f_example/widgets/bullet_line.dart';
import 'package:lens24f_example/widgets/demo_code_block.dart';
import 'package:lens24f_example/widgets/demo_subheading.dart';
import 'package:lens24f_example/widgets/expandable_tile.dart';

class PluginGuideSection extends StatelessWidget {
  const PluginGuideSection({
    super.key,
    required this.expanded,
    required this.onExpandedChanged,
  });

  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExpandableTile(
      leadingIcon: Icons.menu_book_outlined,
      title: 'Using the plugin',
      subtitle: 'Init, scan, and platform setup',
      expanded: expanded,
      onExpandedChanged: onExpandedChanged,
      children: [
        Text(
          'Add lens24f to pubspec.yaml (see doc/INTEGRATION.md for version and '
          'Git pinning), call Lens24f.init once on the main isolate before '
          'any scan, then open the scanner when the user needs card capture.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const DemoSubheading('Initialize'),
        const DemoCodeBlock(code: exampleInitLicenseSnippet),
        const DemoSubheading('Scan'),
        const DemoCodeBlock(code: exampleScanSnippet),
        const DemoSubheading('Example project'),
        const BulletLine(
          text:
              'demo/demo_home_page.dart — full init and scan flow in this app.',
        ),
        const BulletLine(
          text:
              'integration/example_lens24.dart — scan options and result formatting.',
        ),
        const BulletLine(
          text:
              'doc/INTEGRATION.md in the plugin repository — licensing, iOS, and Android setup.',
        ),
        const DemoSubheading('Platform notes'),
        const BulletLine(
          text:
              'iOS 15.6+: use a physical device; run pod install after pub get.',
        ),
        const BulletLine(
          text:
              'Add NSCameraUsageDescription to Info.plist before opening the scanner.',
        ),
        const BulletLine(
          text:
              'Android: applicationId must match the ID on your license when licensed.',
        ),
        const BulletLine(
          text:
              'Android: CAMERA (and related) permissions are merged from the '
              'Lens24 SDK manifest—you do not need to duplicate them in your app.',
        ),
        const BulletLine(
          text:
              'CardScanManualInput is distinct from cancel; do not rely on '
              'native error messages to tell them apart.',
        ),
        const BulletLine(
          text:
              'Wait for each scan future to finish before starting another '
              '(otherwise already_scanning).',
        ),
      ],
    );
  }
}
